# Retro-Gotchi

Mascota virtual retro de escritorio inspirada en los V-Pets y RPG portátiles clásicos de los años 90, con **crianza no lineal, fusiones ocultas, personalización avanzada de carcasas y una Torre de Batalla RPG de 1000+ pisos**.

---

## Características principales

- **6 razas originales × 3 ramas evolutivas + 15 Fusiones ocultas**: Pyro, Aqua, Flora, Umbra, Volt y Terra, con 81 sprites pixel-art 16×16 hechos a medida y pasivas raciales únicas.
- **Evolución no lineal con 3 ritmos configurables**: Clásico V-Pet, Realista Semanal o Ágil, influenciado por cuidados, proteínas/frutas, combates, disciplina y descuidos.
- **Torre de Batalla RPG (1000 pisos + Modo Infinito `∞`)**:
  - Combates por turnos estilo RPG portátil con **tabla de tipos (`×2.0`, `×0.5`, `×4.0`, STAB `×1.25`)**.
  - **Nivel y evolución independientes** dentro de la Torre (`Nv.7` Novato → `Nv.20` Campeón → `Nv.45` Mega/Fusión) sin alterar tu mascota virtual fuera de la Torre.
  - **Más de 30 habilidades aprendibles** con **evaluador inteligente** que indica si la nueva habilidad es mejor y por cuál sustituirla.
  - **4 estados alterados** (`PAR`, `QUE`, `VEN`, `DOR`) y **4 remedios clásicos** (`Antiparalizante`, `Antiquemar`, `Antídoto`, `Despertar`) + Pociones HP y Baterías PP comprables tras cada victoria.
  - **Curación post-victoria tope 80%**, **Bits compartidos al 80%**, **comida gratis cada 10 pisos**, reto **`⚔️ Retar a mi Bestia`** y opción **`↺ Empezar de nuevo`**.
- **Crianza, Minijuegos y Actividades**:
  - 3 minijuegos (Medidor de Fuerza, Esquiva Meteoros, Adivina Lado), Modo Paseo (1h–3h en 4 biomas), Copa Torneo (5 rondas), Duelo 2P local, Pomodoro de 25 min, Reloj Retro, Diario de Recuerdos, Misiones Diarias, Disciplina/Regañar y Renacimiento Heredero.
- **Estudio de Personalización**:
  - 4 formatos de carcasa, 10 colores sólidos, **11 Máscaras Ilustradas coleccionables**, **50 Cartulinas LCD impresas**, cadena metálica con **8 colgantes físicos** y **Taller PNG** para importar tu propia imagen recortada a la carcasa.
  - **7 estilos de pantalla LCD** (Color, DMG Dot-Matrix, GB Pocket, Clásico 97, GB Light, Ámbar CRT, Ciber Neón).
- **Audio Chiptune 8-bit 100% procedural** (síntesis en tiempo real sin archivos externos) y **guardado JSON portable** entre plataformas.

---

## Plataformas y estructura del monorepo

```text
RetroGotchi/
├── macos/       # App nativa macOS 14+ (Swift / SwiftUI / AppKit, carcasa flotante transparente)
├── web/         # Port 1:1 en HTML5 Canvas + ES Modules + Web Audio API (Navegador / PWA)
├── desktop/     # Wrapper Tauri para Windows y Linux (carcasa flotante transparente de escritorio)
├── android/     # Wrapper Capacitor para Android (APK táctil)
└── .github/     # Workflows de GitHub Actions (GitHub Pages + Releases multiplataforma)
```

---

## Compilar e instalar en macOS

Requisitos: macOS 14+ con Command Line Tools (`swiftc`).

```bash
# Compilar Retro-Gotchi.app
./macos/scripts/build_app.sh

# Compilar e instalar directamente en /Applications
./macos/scripts/build_app.sh --install
```

## Ejecutar en Web (sin instalación)

```bash
cd web && python3 -m http.server 8080
# Abre http://localhost:8080 en tu navegador
```

## Compilar en Windows y Linux (Tauri — Carcasa flotante transparente)

Requisitos: Node.js 20+ y Rust (`cargo`). En Linux además `libwebkit2gtk-4.1-dev`.

```bash
cd desktop
npm install
npx tauri icon ../web/icons/icon-512.png
npm run build
```

## Compilar en Android (Capacitor APK)

Requisitos: Node.js 20+, JDK 17 y Android SDK.

```bash
cd android
npm install
npx cap add android
npx cap sync android
cd android && ./gradlew assembleDebug
```

> **CI/CD automático incluido**: al hacer `git push` a `main`, [multiplatform.yml](.github/workflows/multiplatform.yml) despliega la versión **Web en GitHub Pages** y compila automáticamente artefactos para **macOS, Windows, Linux y Android**.

## Controles rápidos

- **Ratón / Táctil**: Clic en iconos superiores/inferiores, botones físicos `A`, `B`, `C`, y arrastra la carcasa libremente por el escritorio.
- **Teclado**:
  - `←` / `A`: Botón A (Siguiente / Izquierda)
  - `Espacio` / `Enter` / `B`: Botón B (Confirmar / Acariciar)
  - `→` / `Esc` / `C`: Botón C (Cancelar / Atrás)
  - `J` / `K` / `L`: Controles del Jugador 2 en Duelo Local

---

## Licencia

Distribuido bajo licencia [MIT](LICENSE).
