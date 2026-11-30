import Foundation
import Security
import Testing
@testable import XHomeMenue

/// Uses self-signed test certificates for `ha.test`, never real hosts. The private keys were discarded.
struct CertificateTrustTests {
    private static let first = """
        MIIDLjCCAhagAwIBAgIUeUEIJeH00VobCI0B6qvX+BFuvfowDQYJKoZIhvcNAQELBQAwEjEQMA4GA1UEAwwHaGEudGVzdDAeFw0y
        NjExMzAwMjQzMzdaFw0yNzExMzAwMjQzMzdaMBIxEDAOBgNVBAMMB2hhLnRlc3QwggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEK
        AoIBAQDmAiW5Lv/jR2MdV3eHa5vJQ39JFpa5Uch2eQh7867m+JlBQH6mCiBkC3e0QMntgmspNJiGZg6aJTbCTUPH2XwcJwHWz7/i
        /XN/K8A5+LdphVttVr9iWfDQOCigaH/2Y1S6rET05uOTdQrTCzjuD0xRWXmBmx6jA1tK0dC0fxZfgqoMr8rCIK2CM/08LYL9mzOQ
        /Yli2KkZHSX9PJ1UaEN7OrKyIJ8yIrgSIexAVslmJ5Ra8fEVporFJGgT0NwJ8QPehbj30BFZMNkFTm2+e0wlkoZ2f+YDnnkt3sH9
        uFkBehraGICx0J2ZY1E+ydR2kU5/DW9nokMAb9NfKDwG/PaHAgMBAAGjfDB6MB0GA1UdDgQWBBQckU1SysProkSoLLkAzVYwnPaf
        XjAfBgNVHSMEGDAWgBQckU1SysProkSoLLkAzVYwnPafXjAPBgNVHRMBAf8EBTADAQH/MBIGA1UdEQQLMAmCB2hhLnRlc3QwEwYD
        VR0lBAwwCgYIKwYBBQUHAwEwDQYJKoZIhvcNAQELBQADggEBAI8yFlHlzwD35Z0QMMPDzG685qbvsBR3WwNdBoFv04A9+y457Adk
        a1I0cyCxsfqn5zKEvSqe3t78aVORpsmr7IcaSUBNK8DwQGAVO3cvmMAN051k4VXAkrQ+VSH0RXmKeTD/1fHKIOMyYBTxKbTNxO4G
        9GUKPr8MjX5mTzrbWst5kHE4PKDR69TptLXCOWT/77QQURs5VLCkxSjZ/ihI5IE6QaJXBS4gv0SzMIt9JSx+tt4nV07i7VkF/cJQ
        lbS1z8eDqqxdEoKpERordC+v29ytd31Ol7bsWn3CtfkbhlCjPG5Eqd8WP3D7PwGJC8gArRevZPLCjZBisk6RojHqUqI=
        """
    private static let second = """
        MIIDLjCCAhagAwIBAgIUZcjahivI7qArj0UkUIc8RIagyI4wDQYJKoZIhvcNAQELBQAwEjEQMA4GA1UEAwwHaGEudGVzdDAeFw0y
        NjExMzAwMjQzMzdaFw0yNzExMzAwMjQzMzdaMBIxEDAOBgNVBAMMB2hhLnRlc3QwggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEK
        AoIBAQD8Da+llNwERvgnq0pSTNWmuMeSF3CzauZXENh0p0sDvb1wlVybNWbIwjGcXMOWQ+FIEGOQimDL600YJRTn2o/rfgQy/v0q
        RiWug5HTSdbGqP6WFnU+hDLmaqfBpMBFCVxw1oxhSK4HanoRB5OMxtvYLGoIrUjJQVbBq0uyRh5qzctk3w1j0AEptPJhRoXl6X1/
        eht73vLFF614ht44+2RZAM1BiPZO6q3TlrwYMXwzA0BrdjWQvWwk2O1a3Pq5H297qPgjG2zfcdZouRCnFWQk/b4xilwgpU+ICsG3
        VtJZgq6IMmRF3Ey505/Win9797eYZPiU9FWYbDqadFkRbD3rAgMBAAGjfDB6MB0GA1UdDgQWBBT4lco+6cXipoHjh6umF54/sv+L
        bzAfBgNVHSMEGDAWgBT4lco+6cXipoHjh6umF54/sv+LbzAPBgNVHRMBAf8EBTADAQH/MBIGA1UdEQQLMAmCB2hhLnRlc3QwEwYD
        VR0lBAwwCgYIKwYBBQUHAwEwDQYJKoZIhvcNAQELBQADggEBAIamCtHA2yPOlZpqZ56H7Q9c/yBhueYBZILDBqvFH/zIgfOLru82
        dvvVk4nMOmsuyakx5YtN2dT2+HZXyVDUbTV3GSPsnVmVmMwPVrxut8HnwwOR0+so50UHddDcX8wAL8I11IZaPimv0piZIP5Ug1Ma
        K0+VyLrjowWI7NF6g7DSM0tPC1KquhQMgU6KPRLRgjN+2QTnw/4I3tGu6+VCUwqUo+qsS2ecOqWl5u96JK3leTkWGY4o3j6YnfRb
        QoQb2I471g2zqCeFMmJEYjYtJIm8D/qul4otn1uAWflcVDeoLX4S04lAOAXBx3vhbfkvPp59bQ2rMbtdGqkKwEZL8TY=
        """

    private let trust = CertificateTrust(defaults: UserDefaults(suiteName: UUID().uuidString)!)

    @Test func untrustedCertificateIsRejectedWithDetails() throws {
        let issue = try #require(trust.evaluate(try serverTrust(Self.first), host: "ha.test", port: 8123))
        #expect(issue.problem == .untrusted)
        #expect(issue.subject == "ha.test")
        #expect(issue.fingerprint.count == 95)
        #expect(try #require(issue.validFrom) < #require(issue.validUntil))
    }

    @Test func systemTrustedCertificateIsAccepted() throws {
        #expect(trust.evaluate(try serverTrust(Self.first, anchored: true), host: "ha.test", port: 443) == nil)
    }

    @Test func expiredCertificateIsDetected() throws {
        let expired = try serverTrust(Self.first, anchored: true, yearsFromNow: 5)
        #expect(trust.evaluate(expired, host: "ha.test", port: 443)?.problem == .expired)
    }

    @Test func hostMismatchIsDetected() throws {
        let other = try serverTrust(Self.first, host: "other.test", anchored: true)
        #expect(trust.evaluate(other, host: "other.test", port: 443)?.problem == .hostMismatch)
    }

    @Test func trustedFingerprintCountsOnlyForItsHostAndPort() throws {
        let issue = try #require(trust.evaluate(try serverTrust(Self.first), host: "ha.test", port: 8123))
        trust.trust(issue)

        #expect(trust.evaluate(try serverTrust(Self.first), host: "HA.test", port: 8123) == nil)
        #expect(trust.evaluate(try serverTrust(Self.first), host: "ha.test", port: 443)?.problem == .untrusted)
        #expect(trust.evaluate(try serverTrust(Self.first), host: "b.test", port: 8123)?.problem == .untrusted)
    }

    @Test(arguments: [true, false])
    func changedCertificateIsRejectedUntilConfirmed(anchored: Bool) throws {
        trust.trust(try #require(trust.evaluate(try serverTrust(Self.first), host: "ha.test", port: 8123)))

        let changed = trust.evaluate(try serverTrust(Self.second, anchored: anchored), host: "ha.test", port: 8123)
        #expect(changed?.problem == .changed)
        trust.trust(try #require(changed))
        #expect(trust.evaluate(try serverTrust(Self.second), host: "ha.test", port: 8123) == nil)
    }

    @Test func removedTrustAsksAgain() throws {
        trust.trust(try #require(trust.evaluate(try serverTrust(Self.first), host: "ha.test", port: 8123)))
        #expect(trust.fingerprints.keys.sorted() == ["ha.test:8123"])

        trust.remove("ha.test:8123")
        #expect(trust.evaluate(try serverTrust(Self.first), host: "ha.test", port: 8123)?.problem == .untrusted)
    }

    private func serverTrust(
        _ base64: String, host: String = "ha.test", anchored: Bool = false, yearsFromNow: Double? = nil
    ) throws -> SecTrust {
        let data = try #require(Data(base64Encoded: base64, options: .ignoreUnknownCharacters))
        let certificate = try #require(SecCertificateCreateWithData(nil, data as CFData))
        var trust: SecTrust?
        SecTrustCreateWithCertificates(certificate, SecPolicyCreateSSL(true, host as CFString), &trust)
        let result = try #require(trust)
        if anchored { SecTrustSetAnchorCertificates(result, [certificate] as CFArray) }
        // Fixed date, so the tests don't fail when the test certificates expire.
        var date = Date(timeIntervalSince1970: 1_796_100_000)
        if let yearsFromNow { date += yearsFromNow * 365 * 86400 }
        SecTrustSetVerifyDate(result, date as CFDate)
        return result
    }
}
