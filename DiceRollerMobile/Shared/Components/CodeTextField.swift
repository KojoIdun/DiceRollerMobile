import SwiftUI

struct CodeTextField: View {
    @Binding var text: String

    private let allowed = CharacterSet(charactersIn: "ABCDEFGHJKLMNPQRSTUVWXYZ23456789")

    private func normalized(_ s: String) -> String {
        let upper = s.uppercased()
        let filtered = upper.unicodeScalars
            .filter { allowed.contains($0) }
            .map(String.init)
            .joined()
        return String(filtered.prefix(5))
    }

    // Base field without onChange; we’ll add the versioned onChange below.
    private var baseField: some View {
        TextField("ABCDE", text: Binding(
            get: { text },
            set: { newValue in
                // Clamp on every keystroke/paste/autofill
                text = normalized(newValue)
            })
        )
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled(true)
        .keyboardType(.asciiCapable)
        .multilineTextAlignment(.center)
        .font(.title)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(SessionCode(text: text).isValid ? Color.green : Color.secondary, lineWidth: 1)
        )
    }

    var body: some View {
        // Safety net: normalize again if something bypasses the setter (rare).
        Group {
            if #available(iOS 17.0, *) {
                baseField.onChange(of: text) { oldValue, newValue in
                    let clamped = normalized(newValue)
                    if clamped != newValue { text = clamped }
                }
            } else {
                baseField.onChange(of: text) { newValue in
                    let clamped = normalized(newValue)
                    if clamped != newValue { text = clamped }
                }
            }
        }
    }
}
