import SwiftUI

/// Stage 4: Socratic 3-Question Thought Challenge with Adaptive Re-Teaching
public struct SocraticQuizView: View {
    @State private var currentQuestionIndex: Int = 0
    @State private var selectedOptionId: Int? = nil
    @State private var hasSubmitted: Bool = false
    @State private var isCorrect: Bool = false
    @State private var showAdaptiveModal: Bool = false
    @State private var isQuizFinished: Bool = false

    public var onRestartJourney: () -> Void

    public init(onRestartJourney: @escaping () -> Void) {
        self.onRestartJourney = onRestartJourney
    }

    private var questions: [SocraticQuestion] { EntanglementQuizBank.questions }
    private var currentQuestion: SocraticQuestion { questions[currentQuestionIndex] }

    public var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                HStack(spacing: 8) {
                    Image(systemName: "brain.head.profile")
                        .foregroundColor(.quantumPurple)
                    Text("PHASE 4: SOCRATIC MASTERY CHECK")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(.quantumPurple)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.quantumPurple.opacity(0.15)))
                .padding(.top, 10)

                if isQuizFinished {
                    // Certificate of Mastery
                    QuizCompletionCelebrationView(onRestartJourney: onRestartJourney)
                } else {
                    // Question Progress
                    VStack(spacing: 6) {
                        HStack(spacing: 8) {
                            ForEach(0..<questions.count, id: \.self) { idx in
                                Capsule()
                                    .fill(idx <= currentQuestionIndex ? Color.quantumCyan : Color.white.opacity(0.2))
                                    .frame(width: idx == currentQuestionIndex ? 36 : 14, height: 6)
                                    .animation(.spring(), value: currentQuestionIndex)
                            }
                        }

                        Text("Challenge \(currentQuestionIndex + 1) of \(questions.count)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.quantumCyan)
                    }

                    // Question Card
                    VStack(alignment: .leading, spacing: 14) {
                        Text(currentQuestion.title)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)

                        Text(currentQuestion.prompt)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.95))
                            .lineSpacing(4)
                    }
                    .quantumCard(glowColor: .quantumCyan, cornerRadius: 18, padding: 18)

                    // Options List
                    VStack(spacing: 12) {
                        ForEach(currentQuestion.options) { option in
                            OptionSelectRow(
                                option: option,
                                isSelected: selectedOptionId == option.id,
                                hasSubmitted: hasSubmitted,
                                isCorrectOption: option.id == currentQuestion.correctOptionId
                            ) {
                                if !hasSubmitted {
                                    HapticFeedback.mediumImpact()
                                    selectedOptionId = option.id
                                }
                            }
                        }
                    }

                    // Feedback or Action Buttons
                    if hasSubmitted {
                        if isCorrect {
                            // Success Card
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.quantumGreen)
                                    Text("Correct Answer!")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.quantumGreen)
                                }

                                Text(currentQuestion.successInsight)
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundColor(.white)
                                    .lineSpacing(3)

                                Button(action: advanceToNextQuestion) {
                                    HStack(spacing: 6) {
                                        Text(currentQuestionIndex + 1 < questions.count ? "Next Challenge" : "Complete Mastery")
                                        Image(systemName: "arrow.right")
                                    }
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(Capsule().fill(Color.quantumGreen))
                                }
                                .buttonStyle(ScaleButtonStyle())
                                .padding(.top, 4)
                            }
                            .quantumCard(glowColor: .quantumGreen, cornerRadius: 16, padding: 16)
                        } else {
                            // Incorrect -> Trigger Adaptive Re-Teaching View
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "sparkles.rectangle.stack.fill")
                                        .foregroundColor(.yellow)
                                    Text("Not Quite — Let's Learn This in a Different Way!")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(.yellow)
                                }

                                Text("Quantum mechanics is famously counter-intuitive. Let's look at this concept through an alternative visual perspective so you can master it.")
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundColor(.white.opacity(0.85))

                                Button(action: {
                                    showAdaptiveModal = true
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "lightbulb.fill")
                                        Text("Open Alternative Lesson & Metaphor")
                                    }
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Capsule().fill(Color.yellow))
                                }
                                .buttonStyle(ScaleButtonStyle())
                            }
                            .quantumCard(glowColor: .yellow, cornerRadius: 16, padding: 16)
                        }
                    } else {
                        // Submit Button
                        Button(action: submitAnswer) {
                            HStack(spacing: 8) {
                                Text("Submit Answer")
                                Image(systemName: "checkmark.circle.fill")
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 12)
                            .background(
                                Capsule()
                                    .fill(selectedOptionId != nil ? Color.quantumCyan : Color.gray.opacity(0.4))
                            )
                            .shadow(color: selectedOptionId != nil ? Color.quantumCyan.opacity(0.4) : Color.clear, radius: 8)
                        }
                        .buttonStyle(ScaleButtonStyle())
                        .disabled(selectedOptionId == nil)
                        .padding(.top, 8)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .sheet(isPresented: $showAdaptiveModal) {
            AdaptiveExplanationModal(
                lesson: currentQuestion.adaptiveAlternativeLesson,
                onRetry: {
                    showAdaptiveModal = false
                    hasSubmitted = false
                    selectedOptionId = nil
                }
            )
            .frame(minWidth: 540, minHeight: 460)
        }
    }

    private func submitAnswer() {
        guard let selected = selectedOptionId else { return }
        hasSubmitted = true
        isCorrect = (selected == currentQuestion.correctOptionId)

        if isCorrect {
            HapticFeedback.success()
        } else {
            HapticFeedback.heavyImpact()
        }
    }

    private func advanceToNextQuestion() {
        if currentQuestionIndex + 1 < questions.count {
            currentQuestionIndex += 1
            selectedOptionId = nil
            hasSubmitted = false
            isCorrect = false
        } else {
            isQuizFinished = true
        }
    }
}

// MARK: - Option Selection Row
private struct OptionSelectRow: View {
    let option: SocraticQuestion.QuizOption
    let isSelected: Bool
    let hasSubmitted: Bool
    let isCorrectOption: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(borderColor, lineWidth: 1.5)
                        .frame(width: 22, height: 22)

                    if isSelected {
                        Circle()
                            .fill(fillColor)
                            .frame(width: 12, height: 12)
                    }
                }
                .padding(.top, 2)

                Text(option.text)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(.white.opacity(0.95))
                    .multilineTextAlignment(.leading)
                    .lineSpacing(3)

                Spacer()
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(bgColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 1.2)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private var borderColor: Color {
        if hasSubmitted {
            if isCorrectOption { return .quantumGreen }
            if isSelected { return .red }
        }
        return isSelected ? .quantumCyan : .white.opacity(0.12)
    }

    private var fillColor: Color {
        if hasSubmitted {
            return isCorrectOption ? .quantumGreen : .red
        }
        return .quantumCyan
    }

    private var bgColor: Color {
        if hasSubmitted {
            if isCorrectOption { return Color.quantumGreen.opacity(0.12) }
            if isSelected { return Color.red.opacity(0.12) }
        }
        return isSelected ? Color.quantumCyan.opacity(0.1) : Color(red: 0.08, green: 0.11, blue: 0.20).opacity(0.7)
    }
}

// MARK: - Adaptive Explanation Modal (Re-teaching with alternate perspective)
public struct AdaptiveExplanationModal: View {
    public let lesson: SocraticQuestion.AlternativeLesson
    public let onRetry: () -> Void

    public var body: some View {
        ZStack {
            Color.quantumDarkBg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack(spacing: 10) {
                        Image(systemName: lesson.analogyIcon)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.yellow)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Adaptive Re-Teaching")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(.yellow)

                            Text(lesson.analogyTitle)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                        }

                        Spacer()
                    }
                    .padding(.top, 16)

                    // Analogy Body
                    Text(lesson.analogyBody)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.white.opacity(0.95))
                        .lineSpacing(4)
                        .quantumCard(glowColor: .yellow, cornerRadius: 16, padding: 16)

                    // Contrast Box
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Key Mental Shift")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)

                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "xmark.circle.fill").foregroundColor(.red).padding(.top, 2)
                            Text(lesson.contrastKeypoint.classicalMyth)
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(.white.opacity(0.8))
                        }

                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.quantumGreen).padding(.top, 2)
                            Text(lesson.contrastKeypoint.quantumTruth)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.quantumGreen)
                        }
                    }
                    .quantumCard(glowColor: .quantumCyan, cornerRadius: 16, padding: 16)

                    // Takeaway & Retry Button
                    Button(action: {
                        HapticFeedback.success()
                        onRetry()
                    }) {
                        HStack(spacing: 8) {
                            Text("I Understand Now — Try Question Again")
                            Image(systemName: "arrow.counterclockwise.circle.fill")
                        }
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.quantumCyan))
                        .shadow(color: Color.quantumCyan.opacity(0.5), radius: 8)
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.bottom, 24)
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

// MARK: - Quiz Completion Celebration
private struct QuizCompletionCelebrationView: View {
    let onRestartJourney: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.quantumCyan, Color.quantumPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 90, height: 90)
                    .shadow(color: Color.quantumCyan.opacity(0.6), radius: 16)

                Image(systemName: "laurel.leading")
                    .font(.system(size: 40))
                    .foregroundColor(.white)
                    .offset(x: -16)

                Image(systemName: "atom")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.black)

                Image(systemName: "laurel.trailing")
                    .font(.system(size: 40))
                    .foregroundColor(.white)
                    .offset(x: 16)
            }
            .padding(.top, 20)

            VStack(spacing: 6) {
                Text("Quantum Entanglement Mastered!")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)

                Text("You have mastered the physics of Bell States, True Indeterminacy, Non-Locality, and the No-Signaling Theorem.")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.horizontal, 20)
            }

            Button(action: {
                HapticFeedback.success()
                onRestartJourney()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Restart Entanglement Journey")
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.black)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Capsule().fill(Color.quantumCyan))
            }
            .buttonStyle(ScaleButtonStyle())
            .padding(.top, 10)
        }
        .quantumCard(glowColor: .quantumCyan, cornerRadius: 24, padding: 24)
    }
}
