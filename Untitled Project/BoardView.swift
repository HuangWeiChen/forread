import SwiftData
import SwiftUI

@Model
final class BoardPost {
    var id: UUID
    var authorEmail: String
    var message: String
    var createdAt: Date

    init(authorEmail: String, message: String) {
        self.id = UUID()
        self.authorEmail = authorEmail
        self.message = message
        self.createdAt = .now
    }
}

struct BoardView: View {
    let accountEmail: String

    @AppStorage("appLanguage") private var appLanguage = "zh-Hant"
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BoardPost.createdAt, order: .reverse) private var posts: [BoardPost]
    @State private var draftMessage = ""
    @FocusState private var isMessageFieldFocused: Bool

    private var trimmedDraftMessage: String {
        draftMessage.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canPost: Bool {
        !trimmedDraftMessage.isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color.boardForest.opacity(0.12),
                        Color.teal.opacity(0.08),
                        Color(.systemBackground)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 18) {
                        boardHeader
                        messageComposer

                        if posts.isEmpty {
                            emptyState
                        } else {
                            postList
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle(localizedBoardText("Community board", "交流留言板", language: appLanguage))
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(Color.boardForest)
    }

    private var boardHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color.boardForest.gradient, in: RoundedRectangle(cornerRadius: 15, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(localizedBoardText("A place to grow together", "一起成長的地方", language: appLanguage))
                        .font(.title3.weight(.bold))
                    Text(localizedBoardText("Share a thought, a win, or a little encouragement.", "分享想法、學習成果，或給彼此一點鼓勵。", language: appLanguage))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Label(
                localizedBoardText(
                    "Signed in as \(accountEmail)",
                    "目前登入：\(accountEmail)",
                    language: appLanguage
                ),
                systemImage: "person.crop.circle.fill"
            )
            .font(.caption)
            .foregroundStyle(Color.boardForest)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.55), lineWidth: 1)
        }
        .shadow(color: Color.boardForest.opacity(0.10), radius: 16, y: 8)
    }

    private var messageComposer: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(localizedBoardText("Leave a message", "留下訊息", language: appLanguage))
                    .font(.headline)

                Spacer()

                Text("\(draftMessage.count)/500")
                    .font(.caption)
                    .foregroundStyle(draftMessage.count > 500 ? .red : .secondary)
            }

            TextEditor(text: $draftMessage)
                .focused($isMessageFieldFocused)
                .frame(minHeight: 92, maxHeight: 130)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .onChange(of: draftMessage) { _, newValue in
                    if newValue.count > 500 {
                        draftMessage = String(newValue.prefix(500))
                    }
                }

            Button {
                addPost()
            } label: {
                Label(
                    localizedBoardText("Post message", "發布留言", language: appLanguage),
                    systemImage: "paperplane.fill"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(Color.boardForest)
            .disabled(!canPost)
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var postList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(localizedBoardText("Latest messages", "最新留言", language: appLanguage))
                .font(.headline)
                .padding(.horizontal, 4)

            ForEach(posts) { post in
                BoardPostCard(
                    post: post,
                    isOwnPost: post.authorEmail == accountEmail,
                    language: appLanguage,
                    onDelete: {
                        modelContext.delete(post)
                    }
                )
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(
                localizedBoardText("No messages yet", "目前還沒有留言", language: appLanguage),
                systemImage: "text.bubble"
            )
        } description: {
            Text(localizedBoardText("Be the first to share something with the community.", "成為第一個和大家分享想法的人吧。", language: appLanguage))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }

    private func addPost() {
        let message = String(trimmedDraftMessage.prefix(500))
        guard !message.isEmpty else { return }

        modelContext.insert(BoardPost(authorEmail: accountEmail, message: message))
        draftMessage = ""
        isMessageFieldFocused = false
    }
}

private struct BoardPostCard: View {
    let post: BoardPost
    let isOwnPost: Bool
    let language: String
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Text(initials)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.boardForest.gradient, in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(post.authorEmail)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)

                    Text(post.createdAt.formatted(.dateTime.month(.abbreviated).day().hour().minute()))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isOwnPost {
                    Menu {
                        Button(role: .destructive, action: onDelete) {
                            Label(
                                localizedBoardText("Delete message", "刪除留言", language: language),
                                systemImage: "trash"
                            )
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .padding(4)
                    }
                    .accessibilityLabel(localizedBoardText("Message options", "留言選項", language: language))
                }
            }

            Text(post.message)
                .font(.body)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.boardForest.opacity(0.08), lineWidth: 1)
        }
    }

    private var initials: String {
        let parts = post.authorEmail.split(separator: "@")
        let name = String(parts.first ?? Substring("?"))
        return String(name.prefix(2)).uppercased()
    }
}

private func localizedBoardText(_ english: String, _ chinese: String, language: String) -> String {
    language == "en" ? english : chinese
}

private extension Color {
    static let boardForest = Color(red: 0.12, green: 0.57, blue: 0.34)
}
