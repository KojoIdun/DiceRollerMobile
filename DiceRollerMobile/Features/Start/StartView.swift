import SwiftUI
import Combine
import Foundation

struct StartView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var api: ApiClient
    @StateObject private var vm = StartViewModel()

    var body: some View {
        VStack(spacing: 24) {
            Text(AppStrings.enterGameCode)
                .font(.title2)
                .bold()

            CodeTextField(text: $vm.codeText)

            VStack(spacing: 12) {
                RoleButton(title: AppStrings.joinAsHost,
                           enabled: vm.isCodeValid && !vm.isCheckingHost,
                           isLoading: vm.isCheckingHost,
                           action: {
                    Task { await vm.handleJoinAsHost(api: api, router: router) }
                })

                RoleButton(title: AppStrings.joinAsPlayer,
                           enabled: vm.isCodeValid,
                           isLoading: false,
                           action: {
                    vm.handleJoinAsPlayer(router: router)
                })
            }

            if vm.hostExists == true {
                HostExistsBanner()
            } else if let err = vm.errorMessage {
                Text(err)
                    .font(.footnote)
                    .foregroundColor(.red)
            }

            Spacer(minLength: 0)
        }
        .padding(24)
        .onAppear { vm.onAppear() }
    }
}
