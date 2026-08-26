import SwiftUI

/// Root macOS & iPadOS Application View featuring the Quantum Playground,
/// 3D Visualizer, and Guided Entanglement Learning Journey.
public struct MainTabView: View {
    @State private var selectedSection: AppSection = .playground

    public enum AppSection: String, CaseIterable, Identifiable {
        case playground = "Quantum Playground"
        case story = "The Layman Story"
        case bridge = "The Quantum Bridge"
        case lab = "3D Entanglement Lab"
        case quiz = "Socratic Mastery Quiz"

        public var id: String { rawValue }

        public var iconName: String {
            switch self {
            case .playground: return "atom"
            case .story: return "sparkles.rectangle.stack.fill"
            case .bridge: return "waveform.path.ecg"
            case .lab: return "cube.transparent.fill"
            case .quiz: return "brain.head.profile"
            }
        }

        public var subtitle: String {
            switch self {
            case .playground: return "1–8 Qubits • Gates • Simulation"
            case .story: return "The Twin Cosmic Crystals"
            case .bridge: return "From Story to Bell States"
            case .lab: return "Interactive Bell State Lab"
            case .quiz: return "3 Deep Thought Challenges"
            }
        }
    }

    public init() {}

    public var body: some View {
        NavigationSplitView {
            // Sidebar Navigation
            List(selection: $selectedSection) {
                // Brand Header
                Section {
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.quantumCyan, Color.quantumPurple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 34, height: 34)
                                .shadow(color: Color.quantumCyan.opacity(0.5), radius: 6)

                            Image(systemName: "atom")
                                .font(.system(size: 16, weight: .black))
                                .foregroundColor(.black)
                        }

                        VStack(alignment: .leading, spacing: 1) {
                            Text("Quantum")
                                .font(.system(size: 17, weight: .black))
                                .foregroundColor(.white)
                            Text("Simulator & Playground")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.quantumCyan)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // Core Mode: Quantum Playground
                Section("Core Playground") {
                    NavigationLink(value: AppSection.playground) {
                        sidebarRow(section: .playground, color: .quantumCyan)
                    }
                }

                // Guided Curriculum: Entanglement Deep-Dive
                Section("Guided Curriculum") {
                    NavigationLink(value: AppSection.story) {
                        sidebarRow(section: .story, color: .cyan)
                    }
                    NavigationLink(value: AppSection.bridge) {
                        sidebarRow(section: .bridge, color: .quantumPurple)
                    }
                    NavigationLink(value: AppSection.lab) {
                        sidebarRow(section: .lab, color: .quantumGreen)
                    }
                    NavigationLink(value: AppSection.quiz) {
                        sidebarRow(section: .quiz, color: .yellow)
                    }
                }
            }
            .listStyle(SidebarListStyle())
            .navigationSplitViewColumnWidth(min: 240, ideal: 270, max: 320)
        } detail: {
            ZStack {
                Color.quantumDarkBg.ignoresSafeArea()

                switch selectedSection {
                case .playground:
                    QuantumPlaygroundView()
                case .story:
                    EntanglementStoryView {
                        withAnimation { selectedSection = .bridge }
                    }
                case .bridge:
                    EntanglementBridgeView {
                        withAnimation { selectedSection = .lab }
                    }
                case .lab:
                    InteractiveEntanglementLabView {
                        withAnimation { selectedSection = .quiz }
                    }
                case .quiz:
                    SocraticQuizView {
                        withAnimation { selectedSection = .playground }
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .frame(minWidth: 1020, minHeight: 700)
    }

    private func sidebarRow(section: AppSection, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: section.iconName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(section.rawValue)
                    .font(.system(size: 13, weight: .semibold))
                Text(section.subtitle)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.55))
            }
        }
        .padding(.vertical, 3)
    }
}
