import SwiftUI

/// Stage 1: Illustrated, interactive narrative explaining Quantum Entanglement to a complete layman
public struct EntanglementStoryView: View {
    @State private var currentChapter: Int = 0
    public var onProceedToQuantum: () -> Void

    public init(onProceedToQuantum: @escaping () -> Void) {
        self.onProceedToQuantum = onProceedToQuantum
    }

    private let totalChapters = 4

    public var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header Badge
                HStack(spacing: 8) {
                    Image(systemName: "sparkles.rectangle.stack.fill")
                        .foregroundColor(.quantumCyan)
                    Text("PHASE 1: THE STORY FOR EVERYONE")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(.quantumCyan)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.quantumCyan.opacity(0.12)))
                .padding(.top, 10)

                // Chapter Navigation Dots & Title
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        ForEach(0..<totalChapters, id: \.self) { idx in
                            Capsule()
                                .fill(idx == currentChapter ? Color.quantumCyan : Color.white.opacity(0.2))
                                .frame(width: idx == currentChapter ? 28 : 8, height: 6)
                                .animation(.spring(), value: currentChapter)
                        }
                    }

                    Text("Chapter \(currentChapter + 1): \(chapterTitle(currentChapter))")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }

                // Interactive Story Scene
                ZStack {
                    switch currentChapter {
                    case 0:
                        StoryScene1_Twins()
                    case 1:
                        StoryScene2_Indeterminacy()
                    case 2:
                        StoryScene3_InstantCollapse()
                    case 3:
                        StoryScene4_EPRParadox()
                    default:
                        StoryScene1_Twins()
                    }
                }
                .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.95)), removal: .opacity))
                .animation(.easeInOut(duration: 0.35), value: currentChapter)

                // Navigation Controls
                HStack(spacing: 16) {
                    if currentChapter > 0 {
                        Button(action: {
                            HapticFeedback.mediumImpact()
                            currentChapter -= 1
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.left")
                                Text("Previous Chapter")
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.08)))
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }

                    Spacer()

                    if currentChapter < totalChapters - 1 {
                        Button(action: {
                            HapticFeedback.mediumImpact()
                            currentChapter += 1
                        }) {
                            HStack(spacing: 6) {
                                Text("Next Chapter")
                                Image(systemName: "arrow.right")
                            }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color.quantumCyan))
                        }
                        .buttonStyle(ScaleButtonStyle())
                    } else {
                        Button(action: {
                            HapticFeedback.success()
                            onProceedToQuantum()
                        }) {
                            HStack(spacing: 8) {
                                Text("Step into the Quantum Realm")
                                Image(systemName: "bolt.fill")
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(
                                LinearGradient(
                                    colors: [Color.quantumCyan, Color.quantumPurple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(Capsule())
                            .shadow(color: Color.quantumCyan.opacity(0.5), radius: 10)
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 16)
        }
    }

    private func chapterTitle(_ idx: Int) -> String {
        switch idx {
        case 0: return "The Twin Cosmic Crystals"
        case 1: return "The Mystery of Indeterminacy"
        case 2: return "The Instantaneous Link"
        case 3: return "Einstein's Spooky Puzzle"
        default: return ""
        }
    }
}

// MARK: - Scene 1: The Twin Cosmic Crystals
private struct StoryScene1_Twins: View {
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 40) {
                VStack(spacing: 8) {
                    ZStack {
                        Circle().fill(Color.quantumCyan.opacity(0.2)).frame(width: 80, height: 80)
                        Circle().stroke(Color.quantumCyan, lineWidth: 2).frame(width: 80, height: 80)
                        Image(systemName: "globe.americas.fill").font(.system(size: 40)).foregroundColor(.quantumCyan)
                    }
                    Text("Alice (Earth)").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                }

                Image(systemName: "arrow.left.and.right")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.quantumPurple)

                VStack(spacing: 8) {
                    ZStack {
                        Circle().fill(Color.quantumPurple.opacity(0.2)).frame(width: 80, height: 80)
                        Circle().stroke(Color.quantumPurple, lineWidth: 2).frame(width: 80, height: 80)
                        Image(systemName: "sparkles").font(.system(size: 40)).foregroundColor(.quantumPurple)
                    }
                    Text("Bob (Kepler-186f)").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                }
            }
            .padding(.vertical, 16)

            Text("Imagine two scientists, Alice on Earth and Bob on a distant planet millions of miles away. Before parting, they created a pair of twin **Entangled Cosmic Crystals** born from the exact same source.")
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(4)
                .multilineTextAlignment(.center)
        }
        .quantumCard(glowColor: .quantumCyan, cornerRadius: 20, padding: 20)
    }
}

// MARK: - Scene 2: The Mystery of Indeterminacy
private struct StoryScene2_Indeterminacy: View {
    @State private var isPulsing: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 30) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.quantumCyan, Color.orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                        .scaleEffect(isPulsing ? 1.1 : 0.95)
                        .shadow(color: Color.quantumCyan.opacity(0.6), radius: 10)

                    Text("?").font(.system(size: 32, weight: .bold)).foregroundColor(.black)
                }

                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.quantumCyan)

                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.quantumPurple, Color.orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                        .scaleEffect(isPulsing ? 1.1 : 0.95)
                        .shadow(color: Color.quantumPurple.opacity(0.6), radius: 10)

                    Text("?").font(.system(size: 32, weight: .bold)).foregroundColor(.black)
                }
            }
            .padding(.vertical, 12)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }

            Text("Crucially: Before anyone looks, the crystals **do not have a fixed color**. They are not secretly blue or gold in advance. They shimmer in a pure, uncommitted quantum blur of **both colors at the exact same time**.")
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(4)
                .multilineTextAlignment(.center)
        }
        .quantumCard(glowColor: .quantumPurple, cornerRadius: 20, padding: 20)
    }
}

// MARK: - Scene 3: The Instantaneous Link
private struct StoryScene3_InstantCollapse: View {
    @State private var hasLooked: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 30) {
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(hasLooked ? Color.quantumCyan : Color.gray.opacity(0.4))
                            .frame(width: 70, height: 70)
                            .shadow(color: hasLooked ? Color.quantumCyan : Color.clear, radius: 12)

                        Text(hasLooked ? "BLUE" : "???")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundColor(hasLooked ? .black : .white)
                    }
                    Text("Alice's Crystal").font(.system(size: 11, weight: .semibold)).foregroundColor(.white.opacity(0.8))
                }

                Image(systemName: "bolt.horizontal.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(hasLooked ? .quantumCyan : .white.opacity(0.2))

                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(hasLooked ? Color.quantumCyan : Color.gray.opacity(0.4))
                            .frame(width: 70, height: 70)
                            .shadow(color: hasLooked ? Color.quantumCyan : Color.clear, radius: 12)

                        Text(hasLooked ? "BLUE" : "???")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundColor(hasLooked ? .black : .white)
                    }
                    Text("Bob's Crystal").font(.system(size: 11, weight: .semibold)).foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(.vertical, 10)

            Button(action: {
                HapticFeedback.heavyImpact()
                withAnimation(.spring()) {
                    hasLooked.toggle()
                }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: hasLooked ? "eye.fill" : "eye.slash.fill")
                    Text(hasLooked ? "Alice Observed: Both Instantly Blue!" : "Tap to have Alice Open her Box")
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.black)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.quantumCyan))
            }
            .buttonStyle(ScaleButtonStyle())

            Text("The moment Alice looks at her crystal, it randomly becomes **Blue**. At that exact same microsecond across billions of miles, Bob's crystal **instantaneously becomes Blue too**! No signal had time to travel through space, yet their fates collapsed together.")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(4)
                .multilineTextAlignment(.center)
        }
        .quantumCard(glowColor: .quantumCyan, cornerRadius: 20, padding: 20)
    }
}

// MARK: - Scene 4: Einstein's Spooky Puzzle
private struct StoryScene4_EPRParadox: View {
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "quote.bubble.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.yellow)

                Text("\"Spooky Action at a Distance!\"\n— Albert Einstein (1935)")
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .foregroundColor(.yellow)
            }
            .padding(.vertical, 6)

            Text("Einstein was uncomfortable with this. He asked: *'Are the crystals secretly pre-programmed, like a pair of shoes placed in two boxes where one is left and one is right?'*\n\nDecades later, physicist **John Bell** devised an experiment that proved Einstein wrong! The crystals are **NOT** pre-programmed shoes. The connection is a genuine, fundamental quantum entanglement that unifies the universe.")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(4)
                .multilineTextAlignment(.center)
        }
        .quantumCard(glowColor: .yellow, cornerRadius: 20, padding: 20)
    }
}
