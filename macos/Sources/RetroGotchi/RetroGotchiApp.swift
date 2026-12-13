import AppKit
import SwiftUI
import UserNotifications
import UniformTypeIdentifiers

/// Custom borderless transparent NSWindow that moves freely across the entire macOS desktop & displays.
final class RetroGotchiDesktopWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect {
        return frameRect
    }
}

@MainActor
@main
final class RetroGotchiAppDelegate: NSObject, NSApplicationDelegate {
    private var window: RetroGotchiDesktopWindow!
    private var glossaryWindow: NSWindow?
    private var masksWindow: NSWindow?
    private let glossaryVM = GlossaryViewModel()
    private let studioVM = StudioViewModel()
    private var statusItem: NSStatusItem?
    private var engine: GameEngine!
    private var keyMonitor: Any?
    private var dragMonitor: Any?

    // Full-desktop smooth drag + charm pendulum sway state
    private var dragStartMouse: NSPoint?
    private var dragLastMouseX: CGFloat = 0
    private var dragStartOrigin: NSPoint?
    private var isDraggingShell: Bool = false

    static func main() {
        let app = NSApplication.shared
        let delegate = RetroGotchiAppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        engine = GameEngine()
        engine.onWindowSettingsChanged = { [weak self] in
            self?.applyWindowPreferences()
            self?.rebuildStatusMenu()
        }
        engine.onOpenGlossaryWindow = { [weak self] in
            self?.showGlossaryWindow()
        }
        engine.onOpenMasksWindow = { [weak self] in
            self?.showMasksGalleryWindow()
        }
        engine.onRequestRenameDialog = { [weak self] in
            self?.showRenameDialog()
        }
        engine.onSendNotification = { [weak self] title, body in
            self?.postMacNotification(title: title, body: body)
        }

        requestNotificationPermissionIfNeeded()
        setupDesktopWindow()
        setupStatusBarItem()
        setupKeyboardMonitor()
        setupFullDesktopDragMonitor()

        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationWillTerminate(_ notification: Notification) {
        engine.saveGame()
        if let m = keyMonitor { NSEvent.removeMonitor(m) }
        if let m = dragMonitor { NSEvent.removeMonitor(m) }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        window.makeKeyAndOrderFront(nil)
        return true
    }

    // MARK: - Borderless Desktop Window

    private func setupDesktopWindow() {
        let initialSize = engine.settings.displaySize.windowSize
        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1280, height: 800)

        var origin = NSPoint(
            x: screenFrame.maxX - initialSize.width - 60,
            y: screenFrame.midY - initialSize.height * 0.5
        )

        if let savedX = engine.settings.windowOriginX, let savedY = engine.settings.windowOriginY {
            let candidate = NSRect(x: savedX, y: savedY, width: initialSize.width, height: initialSize.height)
            if NSScreen.screens.contains(where: { $0.frame.intersects(candidate) }) {
                origin = candidate.origin
            }
        }

        window = RetroGotchiDesktopWindow(
            contentRect: NSRect(origin: origin, size: initialSize),
            styleMask: [.borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.isMovable = true
        window.isMovableByWindowBackground = true
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.acceptsMouseMovedEvents = true

        let rootView = RetroGotchiShellView(
            engine: engine,
            onOpenGlossary: { [weak self] in self?.showGlossaryWindow() },
            onOpenMasks: { [weak self] in self?.showMasksGalleryWindow() },
            onRenamePet: { [weak self] in self?.showRenameDialog() },
            onQuit: { NSApp.terminate(nil) }
        )
        let hostingView = NSHostingView(rootView: rootView)
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor
        window.contentView = hostingView

        applyWindowPreferences()
        window.makeKeyAndOrderFront(nil)
    }

    private func applyWindowPreferences() {
        guard let window = window else { return }
        let targetSize = engine.settings.displaySize.windowSize
        let currentFrame = window.frame
        let newOrigin = NSPoint(
            x: currentFrame.midX - targetSize.width * 0.5,
            y: currentFrame.midY - targetSize.height * 0.5
        )
        window.setFrame(NSRect(origin: newOrigin, size: targetSize), display: true, animate: true)

        switch engine.settings.desktopLayer {
        case .floating:
            window.level = .floating
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        case .normal:
            window.level = .normal
            window.collectionBehavior = [.managed]
        case .desktopPinned:
            window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
            window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        }
    }

    // MARK: - Standalone Glossary & Evolution Guide Window

    @objc private func showMasksGalleryWindow() {
        studioVM.syncFrom(engine.settings.customShell)
        if let existing = masksWindow {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 780, height: 610),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        win.title = "Retro-Gotchi • Estudio (Máscaras, 50 Cartulinas, Charms y Taller PNG)"
        win.isReleasedWhenClosed = false
        win.center()
        win.contentView = NSHostingView(rootView: CustomizationStudioWindowView(engine: engine, vm: studioVM) { [weak self] in
            self?.pickCustomShellImageAction()
        })
        masksWindow = win
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func pickCustomShellImageAction() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.title = "Importar Imagen PNG / JPG para tu Carcasa"
        panel.allowedContentTypes = [.png, .jpeg, .image]
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            if engine.importCustomShellImage(from: url) {
                studioVM.draft.hasImportedImage = true
                studioVM.draft.enabled = true
            } else {
                engine.showBanner("No se pudo cargar la imagen", duration: 2.2)
            }
        }
    }

    @objc private func selectMaskAction(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String {
            if raw == "none" {
                engine.selectSpecialMask(nil)
            } else if let m = SpecialMask(rawValue: raw) {
                engine.selectSpecialMask(m)
            }
        }
    }

    @objc private func showGlossaryWindow() {
        if let existing = glossaryWindow {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 760, height: 590),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        win.title = "Retro-Gotchi • Glosario, Fusiones y Logros"
        win.isReleasedWhenClosed = false
        win.center()
        win.contentView = NSHostingView(rootView: GlossaryWindowView(engine: engine, vm: glossaryVM) { [weak self] in
            self?.showRenameDialog()
        })
        glossaryWindow = win
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func showRenameDialog() {
        guard !engine.pets.isEmpty else { return }
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Bautizar a tu Mascota"
        alert.informativeText = "Escribe un nombre personalizado (máximo 12 caracteres, o déjalo vacío para usar su nombre de especie):"
        alert.addButton(withTitle: "Guardar")
        alert.addButton(withTitle: "Cancelar")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        input.stringValue = engine.pet.customName
        input.placeholderString = engine.pet.speciesName
        alert.accessoryView = input

        if alert.runModal() == .alertFirstButtonReturn {
            engine.renameActivePet(input.stringValue)
        }
    }

    @objc private func openBattleTowerAction() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        engine.openBattleTowerMenu()
    }

    @objc private func openWalkAction() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        engine.openWalkSelector()
    }

    @objc private func togglePomodoroAction() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        engine.togglePomodoroMode()
        rebuildStatusMenu()
    }

    @objc private func toggleClockAction() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        engine.toggleClockMode()
    }

    @objc private func openShopAction() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        engine.openShopMenu()
    }

    // MARK: - Native macOS Notifications & Save Backup Export/Import

    private func requestNotificationPermissionIfNeeded() {
        guard Bundle.main.bundleIdentifier != nil else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func postMacNotification(title: String, body: String) {
        guard Bundle.main.bundleIdentifier != nil else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
    }

    @objc private func exportBackupAction() {
        guard let data = engine.exportSaveData() else { return }
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSSavePanel()
        panel.title = "Exportar Copia de Seguridad de Retro-Gotchi"
        panel.nameFieldStringValue = "RetroGotchi-Backup.json"
        panel.allowedContentTypes = [.json]
        if panel.runModal() == .OK, let url = panel.url {
            do {
                try data.write(to: url, options: .atomic)
                engine.showBanner("¡Copia exportada con éxito!", duration: 2.6)
            } catch {
                engine.showBanner("No se pudo exportar", duration: 2.2)
            }
        }
    }

    @objc private func importBackupAction() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.title = "Importar Copia de Seguridad de Retro-Gotchi"
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url, let data = try? Data(contentsOf: url) {
            if !engine.importSaveData(data) {
                engine.showBanner("Archivo de copia inválido", duration: 2.4)
            }
        }
    }

    @objc private func selectPace(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let pace = EvolutionPace(rawValue: raw) {
            engine.setEvolutionPace(pace)
        }
    }

    @objc private func toggleNotificationsAction() {
        engine.toggleNotifications()
    }

    @objc private func openQuestsAction() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        engine.openDailyQuests()
    }

    @objc private func openSkillsAction() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        engine.openSkillsMenu()
    }

    // MARK: - Smooth Full-Desktop Window Dragging

    private func setupFullDesktopDragMonitor() {
        dragMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .leftMouseDragged, .leftMouseUp]) { [weak self] event in
            let eventType = event.type
            let eventWindowNumber = event.windowNumber

            let consumeEvent: Bool = MainActor.assumeIsolated {
                guard let self = self, eventWindowNumber == self.window.windowNumber else { return false }

                switch eventType {
                case .leftMouseDown:
                    self.dragStartMouse = NSEvent.mouseLocation
                    self.dragLastMouseX = NSEvent.mouseLocation.x
                    self.dragStartOrigin = self.window.frame.origin
                    self.isDraggingShell = false
                    return false

                case .leftMouseDragged:
                    guard let startMouse = self.dragStartMouse,
                          let startOrigin = self.dragStartOrigin else { return false }
                    let current = NSEvent.mouseLocation
                    let dx = current.x - startMouse.x
                    let dy = current.y - startMouse.y
                    if !self.isDraggingShell && hypot(dx, dy) > 4.0 {
                        self.isDraggingShell = true
                    }
                    if self.isDraggingShell {
                        let vx = current.x - self.dragLastMouseX
                        self.dragLastMouseX = current.x
                        // Subtle pendulum sway on the dangling keychain charm!
                        self.engine.charmSwingAngle = max(-26.0, min(26.0, Double(-vx) * 1.4))
                        self.window.setFrameOrigin(NSPoint(x: startOrigin.x + dx, y: startOrigin.y + dy))
                        return true
                    }
                    return false

                case .leftMouseUp:
                    let wasDragging = self.isDraggingShell
                    self.dragStartMouse = nil
                    self.dragStartOrigin = nil
                    self.isDraggingShell = false
                    self.engine.charmSwingAngle = 0.0
                    if wasDragging {
                        let o = self.window.frame.origin
                        self.engine.saveWindowOrigin(x: o.x, y: o.y)
                        return true
                    }
                    return false

                default:
                    return false
                }
            }
            return consumeEvent ? nil : event
        }
    }

    // MARK: - Keyboard Monitor

    private func setupKeyboardMonitor() {
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let chars = event.charactersIgnoringModifiers?.lowercased() ?? ""
            let keyCode = event.keyCode
            let isCommand = event.modifierFlags.contains(.command)
            let eventWindowNumber = event.windowNumber

            let handled: Bool = MainActor.assumeIsolated {
                guard let self = self else { return false }
                if isCommand && chars == "q" {
                    NSApp.terminate(nil)
                    return true
                }
                guard eventWindowNumber == self.window.windowNumber else { return false }

                switch keyCode {
                case 123: self.engine.pressButtonA(); return true
                case 36, 49: self.engine.pressButtonB(); return true
                case 124, 53: self.engine.pressButtonC(); return true
                default: break
                }

                switch chars {
                case "a": self.engine.pressButtonA(); return true
                case "b", "s": self.engine.pressButtonB(); return true
                case "c", "d": self.engine.pressButtonC(); return true
                case "j": self.engine.pressP2Next(); return true
                case "k": self.engine.pressP2Confirm(); return true
                case "l": self.engine.pressP2Special(); return true
                default: return false
                }
            }
            return handled ? nil : event
        }
    }

    // MARK: - Menu Bar Controller

    private func setupStatusBarItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "oval.portrait.fill", accessibilityDescription: "Retro-Gotchi")
            button.title = " Retro-Gotchi"
        }
        rebuildStatusMenu()
    }

    @objc private func toggleVisibility() {
        if window.isVisible {
            window.orderOut(nil)
        } else {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    @objc private func selectForm(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let f = ShellForm(rawValue: raw) {
            engine.setShellForm(f)
        }
    }

    @objc private func selectSkin(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let s = ShellSkin(rawValue: raw) {
            engine.setShellSkin(s)
        }
    }

    @objc private func selectLCD(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let m = LCDMode(rawValue: raw) {
            engine.setLCDMode(m)
        }
    }

    @objc private func selectSize(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let sz = DisplaySize(rawValue: raw) {
            engine.setDisplaySize(sz)
        }
    }

    @objc private func selectLayer(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let l = DesktopLayer(rawValue: raw) {
            engine.setDesktopLayer(l)
        }
    }

    @objc private func toggleSoundAction() { engine.toggleSound() }

    @objc private func disciplinePetAction() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        engine.disciplineAction()
    }

    @objc private func newEggAction() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        engine.openNewEggCreator()
    }

    @objc private func quitApp() { NSApp.terminate(nil) }

    private func rebuildStatusMenu() {
        let menu = NSMenu()

        let showItem = NSMenuItem(title: "Mostrar / Ocultar Retro-Gotchi", action: #selector(toggleVisibility), keyEquivalent: "")
        showItem.target = self
        menu.addItem(showItem)

        let masksGalleryItem = NSMenuItem(title: "🎨 Estudio (Máscaras, 50 Cartulinas, Charms, Taller PNG)", action: #selector(showMasksGalleryWindow), keyEquivalent: "m")
        masksGalleryItem.target = self
        menu.addItem(masksGalleryItem)

        let glossItem = NSMenuItem(title: "Glosario, Diario y Tabla de Fusiones", action: #selector(showGlossaryWindow), keyEquivalent: "g")
        glossItem.target = self
        menu.addItem(glossItem)

        let questsItem = NSMenuItem(title: "Misiones Diarias (🔥\(engine.dailyStreak)d)", action: #selector(openQuestsAction), keyEquivalent: "")
        questsItem.target = self
        menu.addItem(questsItem)

        let towerItem = NSMenuItem(title: "🏰 Torre de Batalla (Infinita)", action: #selector(openBattleTowerAction), keyEquivalent: "")
        towerItem.target = self
        menu.addItem(towerItem)

        let discTitle = engine.petNeedsScolding ? "📢 ¡Regañar / Disciplina! (Travesura)" : "📢 Regañar / Disciplina (\(Int(engine.pet.discipline))%)"
        let discItem = NSMenuItem(title: discTitle, action: #selector(disciplinePetAction), keyEquivalent: "")
        discItem.target = self
        menu.addItem(discItem)

        let walkItem = NSMenuItem(title: "Modo Paseo / Expedición (1h–3h)", action: #selector(openWalkAction), keyEquivalent: "")
        walkItem.target = self
        menu.addItem(walkItem)

        let pomoItem = NSMenuItem(title: engine.pomodoroRunning ? "Detener Pomodoro" : "Modo Pomodoro (25 min)", action: #selector(togglePomodoroAction), keyEquivalent: "")
        pomoItem.target = self
        menu.addItem(pomoItem)

        let clockItem = NSMenuItem(title: "Vista Reloj Digital Retro", action: #selector(toggleClockAction), keyEquivalent: "")
        clockItem.target = self
        menu.addItem(clockItem)

        let shopItem = NSMenuItem(title: "Tienda (Pociones / Accesorios / Fondos)", action: #selector(openShopAction), keyEquivalent: "")
        shopItem.target = self
        menu.addItem(shopItem)

        let skillsItem = NSMenuItem(title: "Árbol de Habilidades (SP)", action: #selector(openSkillsAction), keyEquivalent: "")
        skillsItem.target = self
        menu.addItem(skillsItem)

        let renameItem = NSMenuItem(title: "Renombrar Mascota Actual", action: #selector(showRenameDialog), keyEquivalent: "")
        renameItem.target = self
        menu.addItem(renameItem)

        menu.addItem(.separator())

        // Special Masks Submenu (11 collector masks with lock status!)
        let maskMenu = NSMenu()
        let plainItem = NSMenuItem(title: "Sin Máscara (Usar Color Liso)", action: #selector(selectMaskAction(_:)), keyEquivalent: "")
        plainItem.target = self
        plainItem.representedObject = "none"
        plainItem.state = engine.settings.activeSpecialMask == nil ? .on : .off
        maskMenu.addItem(plainItem)
        maskMenu.addItem(.separator())
        for mask in SpecialMask.allCases {
            let unlocked = engine.isMaskUnlocked(mask)
            let label = unlocked ? mask.displayName : "🔒 \(mask.displayName) (\(mask.requiredAchievement?.title ?? ""))"
            let item = NSMenuItem(title: label, action: #selector(selectMaskAction(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = mask.rawValue
            item.isEnabled = unlocked
            item.state = engine.settings.activeSpecialMask == mask ? .on : .off
            maskMenu.addItem(item)
        }
        let maskRoot = NSMenuItem(title: "Máscaras Especiales", action: nil, keyEquivalent: "")
        maskRoot.submenu = maskMenu
        menu.addItem(maskRoot)

        // Shell Form Submenu (4 hardware models)
        let formMenu = NSMenu()
        for form in ShellForm.allCases {
            let item = NSMenuItem(title: form.displayName, action: #selector(selectForm(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = form.rawValue
            item.state = engine.settings.shellForm == form ? .on : .off
            formMenu.addItem(item)
        }
        let formRoot = NSMenuItem(title: "Formato de Carcasa", action: nil, keyEquivalent: "")
        formRoot.submenu = formMenu
        menu.addItem(formRoot)

        // Shell Skin Submenu (10 finishes)
        let skinMenu = NSMenu()
        for skin in ShellSkin.allCases {
            let item = NSMenuItem(title: skin.displayName, action: #selector(selectSkin(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = skin.rawValue
            item.state = engine.settings.shellSkin == skin ? .on : .off
            skinMenu.addItem(item)
        }
        let skinRoot = NSMenuItem(title: "Color / Skin", action: nil, keyEquivalent: "")
        skinRoot.submenu = skinMenu
        menu.addItem(skinRoot)

        // LCD Mode Submenu (7 retro screens)
        let lcdMenu = NSMenu()
        for mode in LCDMode.allCases {
            let item = NSMenuItem(title: mode.displayName, action: #selector(selectLCD(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = mode.rawValue
            item.state = engine.settings.lcdMode == mode ? .on : .off
            lcdMenu.addItem(item)
        }
        let lcdRoot = NSMenuItem(title: "Pantalla LCD", action: nil, keyEquivalent: "")
        lcdRoot.submenu = lcdMenu
        menu.addItem(lcdRoot)

        // Size Submenu
        let sizeMenu = NSMenu()
        for size in DisplaySize.allCases {
            let item = NSMenuItem(title: size.displayName, action: #selector(selectSize(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = size.rawValue
            item.state = engine.settings.displaySize == size ? .on : .off
            sizeMenu.addItem(item)
        }
        let sizeRoot = NSMenuItem(title: "Tamaño de Visualización", action: nil, keyEquivalent: "")
        sizeRoot.submenu = sizeMenu
        menu.addItem(sizeRoot)

        // Evolution Pace Submenu (3 speeds)
        let paceMenu = NSMenu()
        for pace in EvolutionPace.allCases {
            let item = NSMenuItem(title: pace.displayName, action: #selector(selectPace(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = pace.rawValue
            item.state = engine.settings.evolutionPace == pace ? .on : .off
            paceMenu.addItem(item)
        }
        let paceRoot = NSMenuItem(title: "Ritmo de Evolución", action: nil, keyEquivalent: "")
        paceRoot.submenu = paceMenu
        menu.addItem(paceRoot)

        // Desktop Layer Submenu
        let layerMenu = NSMenu()
        for layer in DesktopLayer.allCases {
            let item = NSMenuItem(title: layer.displayName, action: #selector(selectLayer(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = layer.rawValue
            item.state = engine.settings.desktopLayer == layer ? .on : .off
            layerMenu.addItem(item)
        }
        let layerRoot = NSMenuItem(title: "Modo en Escritorio", action: nil, keyEquivalent: "")
        layerRoot.submenu = layerMenu
        menu.addItem(layerRoot)

        menu.addItem(.separator())

        let eggItem = NSMenuItem(title: "Adoptar Nueva Raza (hasta 4)", action: #selector(newEggAction), keyEquivalent: "")
        eggItem.target = self
        menu.addItem(eggItem)

        let soundItem = NSMenuItem(
            title: engine.settings.soundEnabled ? "Sonido Retro: Activado" : "Sonido Retro: Silenciado",
            action: #selector(toggleSoundAction),
            keyEquivalent: ""
        )
        soundItem.target = self
        menu.addItem(soundItem)

        let notifItem = NSMenuItem(
            title: engine.settings.notificationsEnabled ? "Notificaciones macOS: Activadas" : "Notificaciones macOS: Desactivadas",
            action: #selector(toggleNotificationsAction),
            keyEquivalent: ""
        )
        notifItem.target = self
        menu.addItem(notifItem)

        menu.addItem(.separator())

        let exportItem = NSMenuItem(title: "Exportar Copia de Seguridad...", action: #selector(exportBackupAction), keyEquivalent: "")
        exportItem.target = self
        menu.addItem(exportItem)

        let importItem = NSMenuItem(title: "Importar Copia de Seguridad...", action: #selector(importBackupAction), keyEquivalent: "")
        importItem.target = self
        menu.addItem(importItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Salir de Retro-Gotchi", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem?.menu = menu
    }
}
