import SwiftUI
import Combine
import Foundation

struct JoinFormView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var api: ApiClient
    @EnvironmentObject private var playerStore: PlayerStore
    @StateObject private var vm = JoinFormViewModel()

    let role: JoinRole
    let code: SessionCode

    var body: some View {
        VStack(spacing: 24) {
            Text(role.title)
                .font(.title2).bold()

            Text("Code: \(code.value)")
                .font(.headline)
                .foregroundStyle(.secondary)

            NameTextField(text: $vm.nameText)

            PrimaryButton(title: AppStrings.go,
                          enabled: vm.isGoEnabled,
                          isLoading: vm.isSubmitting,
                          action: {
                Task { await vm.submit(role: role,
                                       code: code,
                                       api: api,
                                       playerStore: playerStore,
                                       router: router) }
            })

            if let err = vm.errorMessage {
                Text(err)
                    .font(.footnote)
                    .foregroundColor(.red)
            }

            Spacer(minLength: 0)
        }
        .padding(24)
        .onAppear {
            vm.prefill(from: playerStore)
        }
    }
}
