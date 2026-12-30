import SwiftUI

struct TeamChatView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var inputText: String = ""
    @FocusState private var isComposerFocused: Bool

    private var currentUserId: String {
        appState.currentUser?.id ?? ""
    }

    var body: some View {
        if horizontalSizeClass == .regular {
            // Split desktop layout matching Chat.css > 900px
            HStack(spacing: 0) {
                conversationList
                    .frame(width: 280)
                    .overlay(alignment: .trailing) {
                        Rectangle().fill(SkillSyncTheme.primary100).frame(width: 2)
                    }
                messagePane
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } else {
            // Mobile list-view / chat-view toggle matching Chat.css <= 900px
            if appState.isChatListVisible || appState.activeConversation == nil {
                conversationList
            } else {
                messagePane
            }
        }
    }

    // MARK: - Conversation List
    private var conversationList: some View {
        ScrollView(showsIndicators: false) {
            if appState.conversations.isEmpty {
                VStack(spacing: 6) {
                    Text("No conversations found.")
                        .font(SkillSyncTheme.font(15))
                        .foregroundStyle(SkillSyncTheme.mutedText)
                    Text("Matched users will appear here.")
                        .font(SkillSyncTheme.font(13))
                        .foregroundStyle(SkillSyncTheme.mutedText.opacity(0.8))
                }
                .padding(32)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(appState.conversations) { conv in
                        let isSelected = appState.activeConversation?.id == conv.id
                        Button {
                            Task { await appState.selectConversation(conv) }
                        } label: {
                            HStack(spacing: 12) {
                                AvatarView(
                                    name: conv.participantName,
                                    imageName: conv.avatarName ?? "default_avatar",
                                    size: 50
                                )
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(conv.participantName)
                                        .font(SkillSyncTheme.font(16, weight: .semibold))
                                        .foregroundStyle(SkillSyncTheme.accent200)
                                        .lineLimit(1)
                                    Text(conv.participantRole)
                                        .font(SkillSyncTheme.font(13))
                                        .foregroundStyle(SkillSyncTheme.text200)
                                        .lineLimit(1)
                                    Text(conv.lastMessage)
                                        .font(SkillSyncTheme.font(12))
                                        .foregroundStyle(SkillSyncTheme.mutedText)
                                        .lineLimit(1)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(SkillSyncTheme.accent200)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(isSelected ? SkillSyncTheme.primary100 : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .stroke(SkillSyncTheme.primary100, lineWidth: 2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(14)
            }
        }
    }

    // MARK: - Message Pane
    private var messagePane: some View {
        VStack(spacing: 0) {
            // Chat Header
            HStack(spacing: 12) {
                if horizontalSizeClass != .regular {
                    Button {
                        withAnimation { appState.isChatListVisible = true }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(SkillSyncTheme.accent200)
                            .padding(8)
                            .background(SkillSyncTheme.primary100)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }

                if let conv = appState.activeConversation {
                    AvatarView(name: conv.participantName, imageName: conv.avatarName, size: 38)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(conv.participantName)
                            .font(SkillSyncTheme.font(16, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.accent200)
                        Text(conv.participantRole)
                            .font(SkillSyncTheme.font(12))
                            .foregroundStyle(SkillSyncTheme.mutedText)
                    }
                } else {
                    Text("Select a chat")
                        .font(SkillSyncTheme.font(16, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.accent200)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(SkillSyncTheme.bg100)
            .overlay(alignment: .bottom) {
                Rectangle().fill(SkillSyncTheme.primary100).frame(height: 2)
            }

            // Message Scroll Area
            if appState.activeConversation == nil {
                Spacer()
                Text("Click on a user to start chatting")
                    .font(SkillSyncTheme.font(14))
                    .foregroundStyle(SkillSyncTheme.mutedText)
                Spacer()
            } else {
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 12) {
                            ForEach(appState.activeMessages) { message in
                                let isSent = message.isSentBy(currentUserId: currentUserId)
                                HStack {
                                    if isSent { Spacer(minLength: 48) }
                                    Text(message.text)
                                        .font(SkillSyncTheme.font(14))
                                        .foregroundStyle(SkillSyncTheme.accent200)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 11)
                                        .background(SkillSyncTheme.primary100)
                                        .clipShape(
                                            UnevenRoundedRectangle(
                                                topLeadingRadius: 20,
                                                bottomLeadingRadius: isSent ? 20 : 0,
                                                bottomTrailingRadius: isSent ? 0 : 20,
                                                topTrailingRadius: 20,
                                                style: .continuous
                                            )
                                        )
                                    if !isSent { Spacer(minLength: 48) }
                                }
                                .id(message.id)
                            }
                        }
                        .padding(16)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onTapGesture {
                        isComposerFocused = false
                    }
                    .onChange(of: isComposerFocused) { _, focused in
                        if focused, let lastId = appState.activeMessages.last?.id {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                withAnimation(.easeOut(duration: 0.25)) {
                                    proxy.scrollTo(lastId, anchor: .bottom)
                                }
                            }
                        }
                    }
                    .onChange(of: appState.activeMessages.count) { _, _ in
                        if let lastId = appState.activeMessages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                    .onAppear {
                        if let lastId = appState.activeMessages.last?.id {
                            proxy.scrollTo(lastId, anchor: .bottom)
                        }
                    }
                }
            }

            // Input Area
            HStack(spacing: 10) {
                TextField(
                    "",
                    text: $inputText,
                    prompt: Text("Type a message...").foregroundStyle(SkillSyncTheme.accent200.opacity(0.45)),
                    axis: .vertical
                )
                .lineLimit(1...5)
                .font(SkillSyncTheme.font(15))
                .foregroundStyle(SkillSyncTheme.accent200)
                .focused($isComposerFocused)
                .disabled(appState.activeConversation == nil)

                Button {
                    let text = inputText
                    inputText = ""
                    Task { await appState.sendMessage(text: text) }
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 19))
                        .foregroundStyle(SkillSyncTheme.accent200)
                        .opacity(appState.activeConversation == nil || inputText.trimmingCharacters(in: .whitespaces).isEmpty ? 0.45 : 1)
                }
                .buttonStyle(.plain)
                .disabled(appState.activeConversation == nil || inputText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(SkillSyncTheme.bg200)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(SkillSyncTheme.primary100, lineWidth: 2)
            )
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
    }
}
