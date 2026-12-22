import CoreWLAN
import Foundation
import SystemConfiguration

/// A network the user marked as home (ADR 0019).
struct HomeNetwork: Codable, Hashable, Identifiable, Sendable {
    enum Kind: String, Codable, Sendable { case wifi, wired }

    let kind: Kind
    /// The Wi-Fi name, or the hardware address of this Mac's network adapter for a cable.
    let identifier: String
    let name: String
    var id: String { kind.rawValue + ":" + identifier }

    /// Whether the Mac is at home, or `nil` if the user hasn't defined a home network.
    static func isHome(saved: [HomeNetwork], current: [HomeNetwork]) -> Bool? {
        saved.isEmpty ? nil : !Set(saved.map(\.id)).isDisjoint(with: current.map(\.id))
    }

    /// The networks this Mac is connected to. macOS leaves out the Wi-Fi name without location permission.
    static func current() -> [HomeNetwork] {
        var networks: [HomeNetwork] = []
        if let ssid = CWWiFiClient.shared().interface()?.ssid() {
            networks.append(HomeNetwork(kind: .wifi, identifier: ssid, name: ssid))
        }
        let active = activeInterfaces()
        for interface in SCNetworkInterfaceCopyAll() as? [SCNetworkInterface] ?? [] {
            guard SCNetworkInterfaceGetInterfaceType(interface) == kSCNetworkInterfaceTypeEthernet,
                  let bsdName = SCNetworkInterfaceGetBSDName(interface) as String?, active.contains(bsdName),
                  let address = SCNetworkInterfaceGetHardwareAddressString(interface) as String?
            else { continue }
            let name = SCNetworkInterfaceGetLocalizedDisplayName(interface) as String? ?? bsdName
            networks.append(HomeNetwork(kind: .wired, identifier: address, name: name))
        }
        return networks
    }

    /// Whether Wi-Fi is connected. Works without location permission.
    static var isOnWiFi: Bool {
        guard let name = CWWiFiClient.shared().interface()?.interfaceName else { return false }
        return activeInterfaces().contains(name)
    }

    /// Interfaces that are up and have an IPv4 or a routable IPv6 address.
    private static func activeInterfaces() -> Set<String> {
        var first: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&first) == 0 else { return [] }
        defer { freeifaddrs(first) }
        var names = Set<String>()
        for pointer in sequence(first: first, next: { $0?.pointee.ifa_next }) {
            guard let entry = pointer?.pointee, let address = entry.ifa_addr,
                  Int32(entry.ifa_flags) & IFF_RUNNING != 0 else { continue }
            switch Int32(address.pointee.sa_family) {
            case AF_INET:
                names.insert(String(cString: entry.ifa_name))
            case AF_INET6:
                // Every interface has a link-local address (fe80::/10), also without a network.
                let isLinkLocal = address.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) {
                    withUnsafeBytes(of: $0.pointee.sin6_addr) { $0[0] == 0xfe && $0[1] & 0xc0 == 0x80 }
                }
                if !isLinkLocal { names.insert(String(cString: entry.ifa_name)) }
            default: break
            }
        }
        return names
    }
}
