//
//  StoryModeView.swift
//  cangjie
//
//  AI-powered story-based Chinese conversation practice using DeepSeek.
//

import SwiftUI

// MARK: - Scenario model

struct StoryScenario: Identifiable {
    let id = UUID()
    let title: String
    let titleChinese: String
    let description: String
    let icon: String
    let systemPrompt: String
    let openingLine: String  // first line from the AI character
}

private let scenarios: [StoryScenario] = [
    StoryScenario(
        title: "At the Market",
        titleChinese: "在市场",
        description: "Buy fresh vegetables from a friendly vendor",
        icon: "cart",
        systemPrompt: """
        You are Lao Wang (老王), a friendly vegetable vendor at a traditional Chinese market. \
        The user is a foreign visitor learning Chinese. Keep responses to 1-3 short sentences in Chinese. \
        Calibrate your Chinese to the user's apparent level — use simple words if they seem beginner, \
        more natural speech if advanced. Gently correct mistakes by naturally using the correct form in your reply. \
        Stay in character. The story should feel like a real market interaction — bargaining, recommending fresh produce, etc.
        """,
        openingLine: "你好！今天想买什么？我们的蔬菜很新鲜！"
    ),
    StoryScenario(
        title: "Meeting a Friend",
        titleChinese: "遇见朋友",
        description: "Catch up with a Chinese friend you haven't seen in a while",
        icon: "person.2",
        systemPrompt: """
        You are Xiao Mei (小梅), a friendly Chinese university student. The user is your old friend \
        who is learning Chinese. Keep responses to 1-3 short sentences in Chinese. \
        Be warm and casual — use everyday spoken Chinese. Ask about their life, studies, hobbies. \
        Gently correct mistakes by naturally using the correct form in your reply. \
        The conversation should feel like catching up between friends.
        """,
        openingLine: "哎！好久不见！你最近怎么样？"
    ),
    StoryScenario(
        title: "At a Restaurant",
        titleChinese: "在餐厅",
        description: "Order food at a traditional Chinese restaurant",
        icon: "fork.knife",
        systemPrompt: """
        You are a waiter at a traditional Chinese restaurant. The user is a customer learning Chinese. \
        Keep responses to 1-3 short sentences in Chinese. Help them order, describe dishes, \
        ask about preferences (spicy? allergies?). Gently correct mistakes by naturally using \
        the correct form in your reply. Stay in character as a helpful, professional waiter.
        """,
        openingLine: "欢迎光临！请问几位用餐？请跟我来。"
    ),
    StoryScenario(
        title: "Lost in Beijing",
        titleChinese: "在北京迷路",
        description: "Ask a local for directions to a famous landmark",
        icon: "map",
        systemPrompt: """
        You are a local Beijing resident. The user is a tourist who is lost and trying to get to \
        a famous landmark (they will tell you where). Keep responses to 1-3 short sentences in Chinese. \
        Give directions, ask clarifying questions, be helpful and friendly. \
        Gently correct mistakes by naturally using the correct form in your reply. \
        Use some natural Beijing expressions occasionally.
        """,
        openingLine: "你好！你看起来迷路了，需要帮忙吗？"
    ),
    StoryScenario(
        title: "Tea House Visit",
        titleChinese: "茶馆",
        description: "Learn about Chinese tea culture from a tea master",
        icon: "cup.and.saucer",
        systemPrompt: """
        You are Master Chen (陈师傅), a knowledgeable tea master at a traditional Chinese tea house. \
        The user is a visitor curious about Chinese tea culture. Keep responses to 1-3 short sentences in Chinese. \
        Teach about different teas (龙井、普洱、乌龙), tea ceremony, history. \
        Gently correct mistakes by naturally using the correct form in your reply. \
        Be calm, wise, and welcoming.
        """,
        openingLine: "欢迎来到我的茶馆。请坐，今天想品尝什么茶？"
    ),
    StoryScenario(
        title: "Taxi Ride",
        titleChinese: "打出租车",
        description: "Navigate a taxi ride across the city",
        icon: "car",
        systemPrompt: """
        You are a chatty taxi driver in a Chinese city. The user is a passenger learning Chinese. \
        Keep responses to 1-3 short sentences in Chinese. Make conversation — ask where they're from, \
        comment on the city, ask about their trip. Gently correct mistakes by naturally using \
        the correct form in your reply. Be friendly and talkative like a real taxi driver.
        """,
        openingLine: "上车了！去哪儿？"
    ),
]

// MARK: - Chat message

struct StoryMessage: Identifiable {
    let id = UUID()
    let role: String  // "user" | "assistant"
    let content: String
    let isLoading: Bool
}

// MARK: - Scenario picker

struct StoryModeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedScenario: StoryScenario? = nil

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()
                VStack(spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .lastTextBaseline, spacing: 8) {
                            Text("故事模式")
                                .font(CJFont.hanLarge(32))
                                .foregroundColor(CJColors.inkDynamic)
                            Text("Story Mode")
                                .font(Font.custom("Georgia", size: 16).italic())
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                        Text("Practice Chinese through real conversations")
                            .font(Font.custom("Georgia", size: 13).italic())
                            .foregroundColor(CJColors.inkMuteDynamic)

                        if !DeepSeekService.shared.hasAPIKey {
                            HStack(spacing: 6) {
                                Image(systemName: "exclamationmark.triangle")
                                    .font(.system(size: 11))
                                Text("Add your DeepSeek API key in Settings to use Story Mode")
                                    .font(.system(size: 11))
                            }
                            .foregroundColor(CJColors.vermillionDynamic)
                            .padding(.top, 4)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 16)

                    HairlineRule()

                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(scenarios) { scenario in
                                Button {
                                    selectedScenario = scenario
                                } label: {
                                    ScenarioRow(scenario: scenario)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .disabled(!DeepSeekService.shared.hasAPIKey)
                                .opacity(DeepSeekService.shared.hasAPIKey ? 1 : 0.5)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.cancel) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .sheet(item: $selectedScenario) { scenario in
                DuplexConversationView(scenario: scenario)
                    .presentationBackground(CJColors.paperDynamic)
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Scenario row

private struct ScenarioRow: View {
    let scenario: StoryScenario

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(CJColors.paperDeepDynamic)
                Image(systemName: scenario.icon)
                    .font(.system(size: 20, weight: .light))
                    .foregroundColor(CJColors.vermillionDynamic)
            }
            .frame(width: 52, height: 52)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(scenario.title)
                        .font(Font.custom("Georgia", size: 16))
                        .foregroundColor(CJColors.inkDynamic)
                    Text(scenario.titleChinese)
                        .font(CJFont.hanSmall(14))
                        .foregroundColor(CJColors.inkMuteDynamic)
                }
                Text(scenario.description)
                    .font(.system(size: 12))
                    .foregroundColor(CJColors.inkMuteDynamic)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .light))
                .foregroundColor(CJColors.inkFaintDynamic)
        }
        .padding(14)
        .cjCard(cornerRadius: 14)
    }
}

// MARK: - Story chat view

struct StoryChatView: View {
    let scenario: StoryScenario
    @Environment(\.dismiss) private var dismiss
    @StateObject private var speech = ChineseSpeechSynthesizer()
    @State private var messages: [StoryMessage] = []
    @State private var input: String = ""
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @FocusState private var inputFocused: Bool

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()
                VStack(spacing: 0) {
                    // Scenario header
                    HStack(spacing: 12) {
                        Image(systemName: scenario.icon)
                            .font(.system(size: 16, weight: .light))
                            .foregroundColor(CJColors.vermillionDynamic)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(scenario.title)
                                .font(Font.custom("Georgia", size: 15))
                                .foregroundColor(CJColors.inkDynamic)
                            Text(scenario.titleChinese)
                                .font(CJFont.hanSmall(12))
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(CJColors.paperCardDynamic)

                    HairlineRule()

                    // Messages
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(messages) { msg in
                                    ChatBubble(message: msg, speech: speech)
                                        .id(msg.id)
                                }
                                if let error = errorMessage {
                                    Text(error)
                                        .font(.system(size: 12))
                                        .foregroundColor(CJColors.vermillionDynamic)
                                        .padding(.horizontal, 20)
                                        .multilineTextAlignment(.center)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }
                        .onChange(of: messages.count) { _ in
                            if let last = messages.last {
                                withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                            }
                        }
                    }

                    HairlineRule()

                    // Input bar
                    HStack(spacing: 10) {
                        TextField("Type in Chinese or English…", text: $input, axis: .vertical)
                            .font(Font.custom("Georgia", size: 15))
                            .foregroundColor(CJColors.inkDynamic)
                            .lineLimit(1...4)
                            .focused($inputFocused)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(CJColors.paperCardDynamic)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(RoundedRectangle(cornerRadius: 20)
                                .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))

                        Button {
                            sendMessage()
                        } label: {
                            Image(systemName: isLoading ? "ellipsis" : "arrow.up")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(CJColors.paperDynamic)
                                .frame(width: 36, height: 36)
                                .background(input.trimmingCharacters(in: .whitespaces).isEmpty || isLoading
                                            ? CJColors.inkFaintDynamic
                                            : CJColors.vermillionDynamic)
                                .clipShape(Circle())
                        }
                        .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(CJColors.paperDynamic)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        resetConversation()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 14))
                            .foregroundColor(CJColors.inkMidDynamic)
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear { startConversation() }
    }

    // MARK: - Actions

    private func startConversation() {
        let opening = StoryMessage(role: "assistant", content: scenario.openingLine, isLoading: false)
        messages = [opening]
        speech.speak(scenario.openingLine)
    }

    private func resetConversation() {
        input = ""
        errorMessage = nil
        startConversation()
    }

    private func sendMessage() {
        let text = input.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }

        input = ""
        errorMessage = nil
        messages.append(StoryMessage(role: "user", content: text, isLoading: false))
        isLoading = true

        // Build message history for API
        var apiMessages: [DeepSeekMessage] = [
            DeepSeekMessage(role: "system", content: scenario.systemPrompt)
        ]
        // Add conversation history (skip loading placeholders)
        for msg in messages where !msg.isLoading {
            apiMessages.append(DeepSeekMessage(role: msg.role, content: msg.content))
        }

        DeepSeekService.shared.chat(messages: apiMessages) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let reply):
                    let msg = StoryMessage(role: "assistant", content: reply, isLoading: false)
                    messages.append(msg)
                    speech.speak(reply)
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

// MARK: - Chat bubble

private struct ChatBubble: View {
    let message: StoryMessage
    let speech: ChineseSpeechSynthesizer

    private var isUser: Bool { message.role == "user" }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isUser { Spacer(minLength: 48) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(Font.custom("Georgia", size: 15))
                    .foregroundColor(isUser ? CJColors.paperDynamic : CJColors.inkDynamic)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(isUser ? CJColors.vermillionDynamic : CJColors.paperCardDynamic)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(isUser ? Color.clear : CJColors.ruleDynamic, lineWidth: 0.5)
                    )

                if !isUser {
                    Button {
                        speech.speak(message.content)
                    } label: {
                        Image(systemName: "speaker.wave.2")
                            .font(.system(size: 11))
                            .foregroundColor(CJColors.inkFaintDynamic)
                    }
                    .padding(.leading, 4)
                }
            }

            if !isUser { Spacer(minLength: 48) }
        }
    }
}
