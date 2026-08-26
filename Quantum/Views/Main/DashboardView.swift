import SwiftUI

/// Student Dashboard Home View displaying module progress, concept list, and learning roadmap
public struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var selectedConcept: Concept?

    public init() {}

    public var body: some View {
        NavigationView {
            ZStack {
                Color.quantumDarkBg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        // Greeting Header
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Welcome back,")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))

                            Text(viewModel.studentName)
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                        // "Continue Learning" Hero Card (Module 1: Key Concepts)
                        NavigationLink(destination: ConceptDetailView(concept: viewModel.nextConceptToLearn)) {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("CONTINUE LEARNING")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(.quantumCyan)

                                        Text(viewModel.currentModule.title)
                                            .font(.system(size: 22, weight: .bold))
                                            .foregroundColor(.white)
                                    }

                                    Spacer()

                                    // Progress Circular Ring
                                    ZStack {
                                        Circle()
                                            .stroke(Color.white.opacity(0.12), lineWidth: 5)
                                            .frame(width: 54, height: 54)

                                        Circle()
                                            .trim(from: 0, to: CGFloat(viewModel.progressPercentage))
                                            .stroke(
                                                LinearGradient(
                                                    colors: [Color.quantumCyan, Color.quantumPurple],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                style: StrokeStyle(lineWidth: 5, lineCap: .round)
                                            )
                                            .rotationEffect(.degrees(-90))
                                            .frame(width: 54, height: 54)

                                        Text("\(viewModel.progressPercentageInt)%")
                                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                                            .foregroundColor(.white)
                                    }
                                }

                                Text(viewModel.currentModule.subtitle)
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundColor(.white.opacity(0.8))

                                HStack {
                                    Text("Next: \(viewModel.nextConceptToLearn.title)")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(.quantumCyan)

                                    Spacer()

                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(.quantumCyan)
                                }
                                .padding(.top, 4)
                            }
                            .quantumCard(glowColor: .quantumCyan, cornerRadius: 20, padding: 18)
                        }
                        .buttonStyle(ScaleButtonStyle())
                        .padding(.horizontal, 16)

                        // Concepts List Section
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Concepts in this Module")
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundColor(.white)

                                Spacer()

                                Text("\(viewModel.progressPercentageInt)% Completed")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.quantumCyan)
                            }
                            .padding(.horizontal, 16)

                            VStack(spacing: 10) {
                                ForEach(Concept.allConcepts) { concept in
                                    NavigationLink(destination: ConceptDetailView(concept: concept)) {
                                        ConceptRowView(
                                            concept: concept,
                                            isCompleted: viewModel.isConceptCompleted(concept)
                                        )
                                    }
                                    .buttonStyle(ScaleButtonStyle())
                                }
                            }
                            .padding(.horizontal, 16)
                        }

                        // Upcoming Curriculum Modules Roadmap
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Upcoming Modules")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                                .padding(.horizontal, 16)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(viewModel.allModules.filter { $0.id != "key-concepts" }) { mod in
                                        UpcomingModuleCard(module: mod)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 4)
                            }
                        }
                        .padding(.bottom, 24)
                    }
                    .padding(.vertical, 10)
                }
            }
            .navigationTitle("Quantum Learning")
        }
        #if os(iOS)
        .navigationViewStyle(StackNavigationViewStyle())
        #endif
    }
}

// MARK: - Concept Row Component
private struct ConceptRowView: View {
    let concept: Concept
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 14) {
            // Status Icon: ✓ or ○
            ZStack {
                Circle()
                    .fill(isCompleted ? Color.quantumGreen.opacity(0.2) : Color.white.opacity(0.06))
                    .frame(width: 36, height: 36)

                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.quantumGreen)
                } else {
                    Circle()
                        .stroke(Color.white.opacity(0.4), lineWidth: 1.5)
                        .frame(width: 14, height: 14)
                }
            }

            // Title & Subtitle
            VStack(alignment: .leading, spacing: 2) {
                Text(concept.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)

                Text(concept.subtitle)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.white.opacity(0.65))
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white.opacity(0.35))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(red: 0.08, green: 0.11, blue: 0.20).opacity(0.8))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isCompleted ? Color.quantumGreen.opacity(0.3) : Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}

// MARK: - Upcoming Module Card
private struct UpcomingModuleCard: View {
    let module: LearningModule

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: module.iconName)
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.5))

                Spacer()

                Text("SOON")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Color.white.opacity(0.1)))
            }

            Text(module.title)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white.opacity(0.8))

            Text(module.subtitle)
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(.white.opacity(0.5))
                .lineLimit(2)
        }
        .frame(width: 160, height: 110)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(red: 0.06, green: 0.08, blue: 0.15).opacity(0.7))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }
}
