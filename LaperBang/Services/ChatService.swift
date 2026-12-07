import Foundation
import Observation

/// Chat rooms + inbox. Swap `MockChatService` for a real socket/API client.
protocol ChatService {
    var threads: [ChatThread] { get }
    func thread(withID id: String) -> ChatThread?
    func markRead(_ threadID: String)
    /// Appends an optimistic outgoing bubble; delivery + read happen async.
    func send(to threadID: String, text: String)
}

@Observable
final class MockChatService: ChatService {

    var threads: [ChatThread] = MockData.seedChatThreads()

    /// Emits the thread ID whenever a new incoming message arrives (for notifications + badges).
    var onIncomingMessage: ((ChatThread) -> Void)?

    private var counter = 0

    func thread(withID id: String) -> ChatThread? {
        threads.first { $0.id == id }
    }

    var totalUnread: Int {
        threads.reduce(0) { $0 + $1.unreadCount }
    }

    func markRead(_ threadID: String) {
        guard let index = threads.firstIndex(where: { $0.id == threadID }) else { return }
        threads[index].unreadCount = 0
    }

    func send(to threadID: String, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = threads.firstIndex(where: { $0.id == threadID }) else { return }

        counter += 1
        let message = ChatMessage(id: "msg-out-\(counter)", text: trimmed, isFromCustomer: true, time: Date(), isRead: false)
        threads[index].messages.append(message)

        // Simulated delivery: read receipt, then an incoming reply from the other side.
        let messageID = message.id
        let reply = MockData.autoReplies[counter % MockData.autoReplies.count]
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            self?.markMessageRead(threadID: threadID, messageID: messageID)
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            self?.appendReply(threadID: threadID, text: reply)
        }
    }

    private func markMessageRead(threadID: String, messageID: String) {
        guard let index = threads.firstIndex(where: { $0.id == threadID }) else { return }
        guard let msgIndex = threads[index].messages.firstIndex(where: { $0.id == messageID }) else { return }
        threads[index].messages[msgIndex].isRead = true
    }

    private func appendReply(threadID: String, text: String) {
        guard let index = threads.firstIndex(where: { $0.id == threadID }) else { return }
        counter += 1
        let reply = ChatMessage(id: "msg-in-\(counter)", text: text, isFromCustomer: false, time: Date(), isRead: true)
        threads[index].messages.append(reply)
        onIncomingMessage?(threads[index])
    }
}
