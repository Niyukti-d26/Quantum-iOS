import Foundation

/// Model representing a thought-provoking conceptual question with adaptive re-teaching content
public struct SocraticQuestion: Identifiable, Equatable, Sendable {
    public let id: Int
    public let title: String
    public let prompt: String
    public let options: [QuizOption]
    public let correctOptionId: Int
    public let successInsight: String
    public let adaptiveAlternativeLesson: AlternativeLesson

    public struct QuizOption: Identifiable, Equatable, Sendable {
        public let id: Int
        public let text: String
        public let feedbackIfSelected: String
    }

    public struct ContrastPoint: Equatable, Sendable {
        public let classicalMyth: String
        public let quantumTruth: String

        public init(classicalMyth: String, quantumTruth: String) {
            self.classicalMyth = classicalMyth
            self.quantumTruth = quantumTruth
        }
    }

    public struct AlternativeLesson: Equatable, Sendable {
        public let analogyTitle: String
        public let analogyIcon: String
        public let analogyBody: String
        public let contrastKeypoint: ContrastPoint
        public let simplifiedTakeaway: String

        public init(
            analogyTitle: String,
            analogyIcon: String,
            analogyBody: String,
            contrastKeypoint: ContrastPoint,
            simplifiedTakeaway: String
        ) {
            self.analogyTitle = analogyTitle
            self.analogyIcon = analogyIcon
            self.analogyBody = analogyBody
            self.contrastKeypoint = contrastKeypoint
            self.simplifiedTakeaway = simplifiedTakeaway
        }
    }
}

/// Adaptive Teaching Engine state & questions
public struct EntanglementQuizBank {
    public static let questions: [SocraticQuestion] = [
        // Question 1
        SocraticQuestion(
            id: 1,
            title: "Question 1: The Nature of State Prior to Measurement",
            prompt: "Before Alice looks at her qubit, does it already secretly have a definite 0 or 1 value (like a coin that has already landed inside a sealed box)?",
            options: [
                SocraticQuestion.QuizOption(
                    id: 1,
                    text: "Yes, the qubit was already secretly 0 or 1 from the moment it was made; measuring just reveals the hidden fact.",
                    feedbackIfSelected: "That is the classical 'Hidden Variable' assumption that Einstein initially proposed, but Bell's Theorem proved false!"
                ),
                SocraticQuestion.QuizOption(
                    id: 2,
                    text: "No, neither qubit has a definite value before measurement. They exist in true quantum superposition until observation forces nature to choose.",
                    feedbackIfSelected: "Correct! The state is genuinely undetermined prior to measurement."
                ),
                SocraticQuestion.QuizOption(
                    id: 3,
                    text: "Yes, Alice's qubit knows its value, but Bob's qubit is completely random.",
                    feedbackIfSelected: "In an entangled pair, both qubits share identical joint indeterminacy."
                )
            ],
            correctOptionId: 2,
            successInsight: "🎯 Outstanding! You understood Bell's Theorem! Entanglement is not classical hidden information; nature remains undetermined until the moment of measurement.",
            adaptiveAlternativeLesson: SocraticQuestion.AlternativeLesson(
                analogyTitle: "The 'Secret Socks' Myth vs. 'Spinning Color Wheels'",
                analogyIcon: "circle.circle",
                analogyBody: "Let's explain this with a different visual analogy:\n\nImagine your friend places a Red sock in one box and a Blue sock in another. When you open your box and find Red, you immediately know the other box has Blue. BUT that is classical! The socks were ALREADY red and blue in advance.\n\nIn Quantum Mechanics, the qubits are **Spinning Color Wheels**. They are NEITHER Red nor Blue in the box! The act of opening the box forces the wheel to freeze into a color, and instantaneously freezes the other wheel to match!",
                contrastKeypoint: SocraticQuestion.ContrastPoint(
                    classicalMyth: "Classical Socks: Pre-determined properties before opening the box.",
                    quantumTruth: "Quantum Qubits: Zero definite state until measurement forces collapse."
                ),
                simplifiedTakeaway: "Entanglement is not hidden classical cards; it is shared quantum potentiality!"
            )
        ),

        // Question 2
        SocraticQuestion(
            id: 2,
            title: "Question 2: Instant Collapse vs. Faster-Than-Light Messages",
            prompt: "If Bob is 10 light-years away in another galaxy and Alice measures her qubit, Bob's qubit collapses instantaneously. Can Alice use this to send a secret Morse-code message to Bob faster than light?",
            options: [
                SocraticQuestion.QuizOption(
                    id: 1,
                    text: "Yes, because the collapse is instantaneous across space, we can transmit data faster than light.",
                    feedbackIfSelected: "Collapse is instant, but because Alice cannot choose which random outcome occurs, no information is transferred!"
                ),
                SocraticQuestion.QuizOption(
                    id: 2,
                    text: "No, because Alice's outcome is completely random (50/50). Bob only sees random noise until Alice sends her results via classical channels (No-Signaling Theorem).",
                    feedbackIfSelected: "Perfect! The No-Signaling Theorem ensures Einstein's cosmic speed limit is preserved."
                ),
                SocraticQuestion.QuizOption(
                    id: 3,
                    text: "Yes, but only if they both measure at the exact same microsecond.",
                    feedbackIfSelected: "Even with synchronized timing, each side sees pure 50/50 noise without classical communication."
                )
            ],
            correctOptionId: 2,
            successInsight: "🌟 Brilliant! You mastered the No-Signaling Theorem. Entanglement creates instant correlations across spacetime, but cannot transmit controllable messages without classical light-speed signals.",
            adaptiveAlternativeLesson: SocraticQuestion.AlternativeLesson(
                analogyTitle: "The 'Synchronized Static Radios' Metaphor",
                analogyIcon: "antenna.radiowaves.left.and.right",
                analogyBody: "Let's look at this through the Radio Static metaphor:\n\nImagine two radios in different galaxies playing static noise. Whenever Radio A produces a random crackle, Radio B plays the exact same crackle at the same time.\n\nCan Alice send a message to Bob? **NO!** Alice cannot force her radio to make a specific crackle on demand. To Bob, his radio is just playing pure random noise. Bob only realizes the magic correlation when Alice sends him a recording via a regular spaceship!",
                contrastKeypoint: SocraticQuestion.ContrastPoint(
                    classicalMyth: "Myth: Instant collapse means instant internet/data transfer.",
                    quantumTruth: "Truth: Randomness prevents sending messages faster than light (No-Signaling)."
                ),
                simplifiedTakeaway: "Entanglement shares instantaneous correlation, not controllable signals!"
            )
        ),

        // Question 3
        SocraticQuestion(
            id: 3,
            title: "Question 3: Changing One Qubit Affects the Joint Measurement",
            prompt: "In the Bell state (|00⟩ + |11⟩)/√2, if Alice applies a bit-flip X gate to her qubit before measuring, what will Alice and Bob find when they both measure?",
            options: [
                SocraticQuestion.QuizOption(
                    id: 1,
                    text: "Bob's qubit is unaffected by Alice's gate, so they will still always measure identical values (0 with 0, or 1 with 1).",
                    feedbackIfSelected: "Because the state is entangled, transforming Alice's qubit transforms the joint wavefunction for both!"
                ),
                SocraticQuestion.QuizOption(
                    id: 2,
                    text: "The state becomes (|10⟩ + |01⟩)/√2. Now, whenever Alice measures 0, Bob will measure 1 (and vice-versa). Changing Alice's qubit completely flipped the correlation!",
                    feedbackIfSelected: "Spot on! Applying X_A converted |Φ⁺⟩ into |Ψ⁺⟩, creating perfect anti-correlation."
                ),
                SocraticQuestion.QuizOption(
                    id: 3,
                    text: "The entanglement is immediately broken and both qubits become 0.",
                    feedbackIfSelected: "Unitary gates preserve 100% entanglement; they just rotate between the 4 Bell states."
                )
            ],
            correctOptionId: 2,
            successInsight: "🏆 Mastery Achieved! You understand how local operations on one qubit dynamically modify the shared global entangled state!",
            adaptiveAlternativeLesson: SocraticQuestion.AlternativeLesson(
                analogyTitle: "The 'Twin Inverted Mirror Dials' Metaphor",
                analogyIcon: "arrow.triangle.swap",
                analogyBody: "Let's re-examine this with the Twin Mirror Dials:\n\nOriginally in (|00⟩ + |11⟩), the two dials are locked in parallel: (0 mirrors 0, 1 mirrors 1).\n\nWhen Alice applies the X gate, she flips her dial upside-down ($0 \\to 1$ and $1 \\to 0$).\n\nBecause the system is described by a single joint wavefunction, the terms become (|10⟩ + |01⟩). Now, whenever Alice's dial points to 1, Bob's dial points to 0. Alice's local rotation completely reversed the global relationship!",
                contrastKeypoint: SocraticQuestion.ContrastPoint(
                    classicalMyth: "Myth: Acting on one qubit has zero effect on the measurement correlation.",
                    quantumTruth: "Truth: Local unitary gates rotate the joint Bell state (|Φ⁺⟩ ↔ |Ψ⁺⟩)."
                ),
                simplifiedTakeaway: "Rotating Qubit A transforms the joint Bell state for both Alice and Bob!"
            )
        )
    ]
}
