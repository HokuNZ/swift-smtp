import Testing
import Foundation
import NIO
import NIOPosix
@testable import SwiftSMTP

@Suite
struct MailerSendRawDataTests {
    @Test
    func emptyRecipientsFutureFailsImmediately() async throws {
        // Empty `to` must fail with MissingRecipientsError without opening a connection.
        // The async overload delegates to this future via .get(), so this covers both surfaces.
        let group = MultiThreadedEventLoopGroup(numberOfThreads: 1)
        let mailer = Mailer(
            group: group,
            configuration: .init(server: .init(hostname: "smtp.example.invalid"))
        )

        let future: EventLoopFuture<Void> = mailer.send(Data(), from: "sender@example.com", to: [])
        await #expect(throws: MissingRecipientsError.self) {
            try await future.get()
        }

        try await group.shutdownGracefully()
    }
}
