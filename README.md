# Quantum Computing Learning App (macOS)

An interactive, student-focused quantum computing educational application built natively for **macOS** with **SwiftUI** and Apple's **Metal** framework.

---

## 🌟 Core Features

### 1. Quantum Entanglement Module
- **Stage 1: Layman Story Mode**: An illustrated, 4-chapter narrative explaining quantum entanglement through *The Tale of the Twin Cosmic Crystals*.
- **Stage 2: The Quantum Bridge**: Translating intuitive concepts into 2-qubit mathematics, tensor products, and the 4 Bell basis states ($|\Phi^+\rangle, |\Phi^-\rangle, |\Psi^+\rangle, |\Psi^-\rangle$).
- **Stage 3: Interactive 3D Metal Lab ("Change One → Affects the Other")**:
  - Dual 3D Metal Bloch Spheres (Qubit A & Qubit B) with a pulsating quantum energy tether.
  - Interactive gate transformations ($X_A, Z_A, H_A, X_B, Z_B, \text{CNOT}$).
  - Instantaneous correlated wavefunction collapse on measurement.
- **Stage 4: Socratic 3-Question Challenge with Adaptive Re-Teaching**:
  - Thought-provoking conceptual questions covering True Indeterminacy, the No-Signaling Theorem, and Bell state manipulation.
  - Adaptive feedback engine that re-teaches using alternative analogies upon incorrect attempts.

### 2. Native 3D Metal Bloch Sphere Engine
- Real-time 3D GPU rendering using Metal Shading Language (MSL).
- Custom Blinn-Phong lighting, translucent glass shell, and Fresnel quantum glow.
- macOS native mouse-drag orbit, scroll-to-zoom, and double-click camera reset.

### 3. Mathematically Rigorous Quantum Simulation
- Complex number arithmetic and $2\times 2$ / $4\times 4$ unitary matrix operations.
- Pure state Dirac notation string formatting ($|\psi\rangle = \alpha|0\rangle + \beta|1\rangle$).
- Reduced density matrices, Concurrence, and Entanglement Entropy.

---

## 🚀 Getting Started

### Prerequisites
- macOS 13.0 (Ventura) or later
- Xcode 15.0 or later
- Apple Silicon (M1/M2/M3/M4/M5) or Intel Mac

### Running in Xcode
1. Clone this repository:
   ```bash
   git clone <YOUR_PRIVATE_REPO_URL>
   cd Quantum
   ```
2. Open `Quantum.xcodeproj` in Xcode.
3. Select **My Mac** as the run destination.
4. Press **⌘R** to build and run.

### Running Unit Tests
```bash
swift test
```

---

## 🏛 Architecture

```
Quantum/
├── Core/
│   ├── Math/                # Complex numbers & matrix operators
│   ├── QuantumEngine/       # Quantum state, gates, Bloch vectors, simulator
│   └── EntanglementQuiz/    # Socratic questions & adaptive lessons
├── MetalRenderer/
│   ├── Shaders/             # Metal Shading Language (MSL) shaders
│   ├── Geometry/            # 3D mesh generation & matrix transforms
│   └── BlochSphereRenderer  # MTKViewDelegate rendering loop
└── Views/
    ├── Entanglement/        # Story, Bridge, 3D Lab, and Socratic Quiz views
    ├── Metal/               # Dual 3D Metal container & HUD overlays
    └── Main/                # macOS NavigationSplitView sidebar
```
