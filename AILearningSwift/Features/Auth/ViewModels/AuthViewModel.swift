import Foundation
import GoogleSignIn
import UIKit
import Supabase
import CryptoKit

func sha256Hex(_ s: String) -> String {
  SHA256.hash(data: Data(s.utf8)).map { String(format: "%02x", $0) }.joined()
}

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var user: AppUser? = nil
    @Published var isRestoring = false
    @Published var errorMessage: String?
    private var userService = UserService.shared
    private var supabase: SupabaseClient
    // Your Web client ID from Google Cloud Console
    private let webClientID = "183873965472-sprarnq44vol81ae3regrsc07qi5qle2.apps.googleusercontent.com"
    
    public init(){
        self.supabase = SupabaseManager.shared
        Task { await supabase.auth.startAutoRefresh()}
    }
    func restore(email: String?, userName: String?) async {
        guard !isRestoring else { return }
        isRestoring = true
        defer { isRestoring = false }
        do {
            let session = try await supabase.auth.session
            let appUser = try await self.userService
                .upsertUser(uuid: session.user.id, email: email, userName: userName)
            self.user = appUser
        }
        catch {
            errorMessage = error.localizedDescription
        }
    }

    @MainActor
    func signIn() async {
        GIDSignIn.sharedInstance.configuration = .init(clientID: webClientID)
        guard
            let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController
        else {
            errorMessage = "No presenting controller"
            return
        }
        do {
            let nonce = UUID().uuidString
            let hashedNonce = sha256Hex(nonce)
            let result = try await GIDSignIn.sharedInstance.signIn( withPresenting: root, hint: nil,additionalScopes:nil, nonce: hashedNonce)
            let user = try await result.user.refreshTokensIfNeeded()
            await exchangeToken(user: user, nonce: nonce)
        } catch {
            errorMessage = error.localizedDescription
        }
        
    }
    func exchangeToken(user:GIDGoogleUser, nonce: String?) async {

        guard let idToken = user.idToken?.tokenString else {
            errorMessage = "No ID token"
            return
        }
        let accessToken = user.accessToken.tokenString
        do {
        try await supabase.auth.signInWithIdToken(
            credentials: OpenIDConnectCredentials(
            provider: .google,
            idToken: idToken,
            accessToken: accessToken,
            nonce: nonce)
        )
            guard let profile = user.profile else {
                errorMessage = "No profile"
                return
            }
            await self.restore(email: profile.email, userName: profile.name)
        }
        catch {
            errorMessage = error.localizedDescription
        }

    }
    
    func signOut() async {
        do {
            try await supabase.auth.signOut()
            self.user = nil
        }
        catch {
            errorMessage = error.localizedDescription
        }
    }
}
