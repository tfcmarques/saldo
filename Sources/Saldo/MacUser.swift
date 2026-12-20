import AppKit
import Collaboration

/// The Mac account's picture, from the same place the login window reads it.
@MainActor
enum MacUser {
    static let picture: NSImage? = {
        guard !TestDataMode.isActive else { return nil }
        let identity = CBIdentity(name: NSUserName(), authority: CBIdentityAuthority.default())
        return (identity as? CBUserIdentity)?.image
    }()
}
