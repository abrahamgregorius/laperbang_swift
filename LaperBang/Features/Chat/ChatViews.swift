import SwiftUI
import UIKit

// MARK: - Chat Penjual (C3) / generic room

struct ChatRoomView: View {
    @Environment(AppEnvironment.self) private var app
    @State private var threadID: String
    @State private var draft = ""

    init(threadID: String) {
        _threadID = State(initialValue: threadID)
    }

    private var thread: ChatThread? {
        app.chatService.thread(withID: threadID)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if let thread, let orderRef = thread.orderRef {
                        orderChip(orderRef: orderRef, vendorName: thread.name)
                    }

                    if let thread, !thread.messages.isEmpty {
                        datePill
                    }

                    if let thread {
                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(thread.messages) { message in
                                if message.isFromCustomer {
                                    CustomerBubble(message: message)
                                } else {
                                    VendorBubble(name: thread.name, role: thread.role, message: message)
                                }
                            }
                        }
                    } else {
                        EmptyStateView(
                            systemImage: "bubble.left",
                            title: "Belum ada pesan",
                            caption: "Mulai percakapan dengan mengirim pesan pertamamu."
                        )
                        .padding(.top, 60)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 100)
            }
            .scrollIndicators(.hidden)

            composer
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text("● Penjual • Aktif")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textMuted)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if let url = URL(string: "tel://6281234567890") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Image(systemName: "phone")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                        .frame(width: 38, height: 38)
                        .overlay(Circle().strokeBorder(Theme.cardBorder, lineWidth: 1))
                }
            }
        }
        .onAppear {
            if let thread {
                app.chatService.markRead(thread.id)
            }
        }
    }

    private var title: String {
        thread?.name ?? "Chat"
    }

    private func orderChip(orderRef: String, vendorName: String) -> some View {
        Text("#\(orderRef) · \(vendorName)")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Theme.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(hex: 0xDBEAFE))
            .clipShape(Capsule())
    }

    private var datePill: some View {
        Text("HARI INI")
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(Theme.textMuted)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(Color(hex: 0xE2E8F0))
            .clipShape(Capsule())
            .frame(maxWidth: .infinity)
    }

    private var composer: some View {
        VStack(spacing: 6) {
            HStack(spacing: 12) {
                Image(systemName: "paperclip")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x64748B))
                TextField("Tulis pesan", text: $draft)
                    .font(.system(size: 14))
                    .padding(.horizontal, 14)
                    .frame(height: 42)
                    .background(Color(hex: 0xE2E8F0).opacity(0.7))
                    .clipShape(Capsule())
                Button {
                    sendMessage()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Theme.primary)
                        .clipShape(Circle())
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.white)

            DragIndicator()
                .padding(.bottom, 8)
        }
        .background(Color.white)
        .clipShape(RoundedCorners(radius: 18))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: -3)
    }

    private func sendMessage() {
        let text = draft
        draft = ""
        app.chatService.send(to: threadID, text: text)
    }
}

// MARK: - Bubbles

private struct VendorBubble: View {
    let name: String
    let role: ChatRole
    let message: ChatMessage

    private var senderLabel: String {
        if case .penjual = role {
            return name.split(separator: " ").first.map(String.init) ?? name
        }
        return name
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            AvatarCircle(size: 32)
            VStack(alignment: .leading, spacing: 3) {
                Text(senderLabel)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textMuted)
                HStack(alignment: .bottom) {
                    Text(message.text)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text(Fmt.clock(message.time))
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.textMuted)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .frame(maxWidth: 250, alignment: .leading)
            }
            Spacer(minLength: 0)
        }
    }
}

private struct CustomerBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            Spacer(minLength: 40)
            HStack(alignment: .bottom, spacing: 6) {
                Text(message.text)
                    .font(.system(size: 14))
                    .foregroundStyle(.white)
                Text(Fmt.clock(message.time))
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.8))
                if message.isRead {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Theme.primary)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .frame(maxWidth: 260, alignment: .trailing)
        }
    }
}

// MARK: - Daftar Chat (S3) — seller inbox, reused for the customer's message inbox

struct DaftarChatView: View {
    @Environment(AppEnvironment.self) private var app

    var body: some View {
        ZStack {
            Theme.warmGradient.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(app.chatService.threads) { thread in
                        ChatThreadRow(thread: thread) {
                            app.router.push(.chat(thread.id), on: app.selectedTab)
                        }
                    }
                    if app.chatService.threads.isEmpty {
                        EmptyStateView(
                            systemImage: "bubble.left",
                            title: "Belum ada pesan",
                            caption: "Percakapan dengan penjual dan jastipper akan muncul di sini."
                        )
                        .padding(.top, 60)
                    }
                }
                .padding(18)
                .padding(.top, 8)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("Pesan")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Inbox rows show unread badges; opening the list marks nothing —
            // per-thread read happens when the room opens.
        }
    }
}

struct ChatThreadRow: View {
    @Environment(AppEnvironment.self) private var app
    let thread: ChatThread
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                AvatarCircle(size: 46)
                VStack(alignment: .leading, spacing: 3) {
                    Text(thread.name)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text(thread.lastMessage?.text ?? "")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textMuted)
                        .lineLimit(1)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 6) {
                    if let last = thread.lastMessage {
                        Text(chatTimestamp(last.time))
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textMuted)
                    }
                    if thread.unreadCount > 0 {
                        Text("\(thread.unreadCount)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 19, height: 19)
                            .background(Theme.primary)
                            .clipShape(Circle())
                    }
                }
            }
            .padding(14)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }

    private func chatTimestamp(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDate(date, inSameDayAs: Date()) {
            return Fmt.clock(date)
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()),
           calendar.isDate(date, inSameDayAs: yesterday) {
            return "Kemarin"
        }
        return Fmt.shortDate(date)
    }
}

// MARK: - Notifikasi (C7)

struct NotifikasiView: View {
    @Environment(AppEnvironment.self) private var app

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            if app.notifications.isEmpty {
                EmptyStateView(
                    systemImage: "shippingbox",
                    title: "Belum ada notifikasi",
                    caption: "Pembaruan status pesanan dan pesan dari penjual akan muncul di sini.",
                    buttonTitle: "Kembali ke Beranda",
                    buttonIcon: "arrow.counterclockwise"
                ) {
                    app.router.resetToBeranda()
                    app.selectedTab = .beranda
                }
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(app.notifications) { notification in
                            NotificationRow(notification: notification)
                        }
                    }
                    .padding(18)
                }
            }
        }
        .navigationTitle("Notifikasi")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text("Notifikasi")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    Text("Pembaruan pesananmu")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textMuted)
                }
            }
        }
        .onAppear {
            app.markAllNotificationsRead()
        }
    }
}

private struct NotificationRow: View {
    let notification: AppNotification

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(Theme.tintBlue)
                .frame(width: 38, height: 38)
                .overlay(
                    Image(systemName: "bell.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                )
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(notification.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color(hex: 0x0F172A))
                    if !notification.isRead {
                        Circle().fill(Theme.primary).frame(width: 7, height: 7)
                    }
                }
                Text(notification.body)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textMuted)
                Text(Fmt.chatTimestamp(notification.date))
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: 0x94A3B8))
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}
