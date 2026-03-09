import SwiftUI
import Combine


struct ContentView: View {
    @StateObject private var vm = QuizVM()

    var body: some View {
        VStack {
            if vm.isLoading {
                Spacer()
                ProgressView("Loading questions…")
                Spacer()

            } else if let err = vm.errorMsg {
                Spacer()
                VStack(spacing: 16) {
                    Image(systemName: "wifi.exclamationmark").font(.largeTitle).foregroundColor(.red)
                    Text(err).multilineTextAlignment(.center).foregroundColor(.secondary)
                    Button("Try Again") { vm.start() }.buttonStyle(.borderedProminent).tint(.purple)
                }
                .padding()
                Spacer()

            } else if vm.questions.isEmpty {
                Spacer()
                VStack(spacing: 20) {
                    Image(systemName: "questionmark.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.purple)
                    Text("Pop Quiz").font(.largeTitle.bold())
                    Text("10 questions · 15 seconds each")
                        .foregroundColor(.secondary)
                    Button("Start Quiz") { vm.start() }
                        .buttonStyle(.borderedProminent)
                        .tint(.purple)
                        .controlSize(.large)
                }
                Spacer()

            } else if vm.finished {
                Spacer()
                VStack(spacing: 16) {
                    Text(vm.score >= 8 ? "🏆" : vm.score >= 5 ? "🎉" : "💪")
                        .font(.system(size: 60))
                    Text("\(vm.score) / \(vm.questions.count)")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundColor(.purple)
                    Text(vm.score >= 8 ? "Excellent!" : vm.score >= 5 ? "Good job!" : "Keep practicing!")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Button("Play Again") { vm.start() }
                        .buttonStyle(.borderedProminent)
                        .tint(.purple)
                        .controlSize(.large)
                    Button("Home") { vm.reset() }
                        .foregroundColor(.secondary)
                }
                Spacer()

            } else if let q = vm.current {
                // Progress
                ProgressView(value: Double(vm.index) / Double(vm.questions.count))
                    .tint(.purple)
                    .padding(.horizontal)
                    .padding(.top)

                HStack {
                    Text("Q \(vm.index + 1) / \(vm.questions.count)")
                        .font(.caption).foregroundColor(.secondary)
                    Spacer()
                    Text("Score: \(vm.score)")
                        .font(.caption.bold()).foregroundColor(.purple)
                }
                .padding(.horizontal)
                .padding(.top, 6)

                // Timer
                Text("\(vm.timeLeft)")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(vm.timeLeft > 10 ? .green : vm.timeLeft > 5 ? .orange : .red)
                    .padding(.vertical, 12)

                // Question
                Text(q.text)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.bottom, 20)

                // Answers
                VStack(spacing: 10) {
                    ForEach(q.answers, id: \.self) { ans in
                        Button(action: { vm.select(ans) }) {
                            HStack {
                                Text(ans).multilineTextAlignment(.leading)
                                Spacer()
                                if vm.selected != nil {
                                    if ans == q.correct {
                                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                    } else if ans == vm.selected {
                                        Image(systemName: "xmark.circle.fill").foregroundColor(.red)
                                    }
                                }
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(answerBg(ans, correct: q.correct))
                            .foregroundColor(answerFg(ans, correct: q.correct))
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .stroke(answerBorder(ans, correct: q.correct), lineWidth: 1.5))
                        }
                        .disabled(vm.selected != nil)
                    }
                }
                .padding(.horizontal)

                if vm.selected == "TIME_UP" {
                    Text("⏱ Time's up!").foregroundColor(.red).padding(.top, 8)
                }

                Spacer()

                if vm.selected != nil {
                    Button(vm.isLast ? "See Results" : "Next →") { vm.next() }
                        .buttonStyle(.borderedProminent)
                        .tint(.purple)
                        .controlSize(.large)
                        .padding(.bottom, 32)
                }
            }
        }
    }

    func answerBg(_ ans: String, correct: String) -> Color {
        guard let sel = vm.selected else { return Color(.secondarySystemBackground) }
        if ans == correct { return .green.opacity(0.15) }
        if ans == sel     { return .red.opacity(0.15) }
        return Color(.secondarySystemBackground)
    }

    func answerFg(_ ans: String, correct: String) -> Color {
        guard let sel = vm.selected else { return .primary }
        if ans == correct { return .green }
        if ans == sel     { return .red }
        return .primary
    }

    func answerBorder(_ ans: String, correct: String) -> Color {
        guard let sel = vm.selected else { return Color(.separator) }
        if ans == correct { return .green }
        if ans == sel     { return .red }
        return Color(.separator)
    }
}
