import Foundation

/// Global notification used by WSClient to broadcast every inbound WS message
/// to interested views/view models.
extension Notification.Name {
    static let wsInbound = Notification.Name("wsInbound")
}
