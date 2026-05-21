//
//  DeepSeekService.swift
//  cangjie
//
//  DeepSeek API client — OpenAI-compatible endpoint.
//

import Foundation

struct DeepSeekMessage: Codable {
    let role: String    // "system" | "user" | "assistant"
    let content: String
}

class DeepSeekService {
    static let shared = DeepSeekService()
    private let baseURL = "https://api.deepseek.com/chat/completions"
    private let model = "deepseek-chat"

    private var apiKey: String {
        UserDefaults.standard.string(forKey: "deepseekAPIKey") ?? ""
    }

    var hasAPIKey: Bool { !apiKey.isEmpty }

    func chat(messages: [DeepSeekMessage], completion: @escaping (Result<String, Error>) -> Void) {
        guard !apiKey.isEmpty else {
            completion(.failure(NSError(domain: "DeepSeek", code: 401,
                userInfo: [NSLocalizedDescriptionKey: "No API key set. Please add your DeepSeek API key in Settings."])))
            return
        }

        guard let url = URL(string: baseURL) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 30

        let body: [String: Any] = [
            "model": model,
            "messages": messages.map { ["role": $0.role, "content": $0.content] },
            "max_tokens": 300,
            "temperature": 0.8,
            "stream": false
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let choices = json["choices"] as? [[String: Any]],
                  let first = choices.first,
                  let message = first["message"] as? [String: Any],
                  let content = message["content"] as? String
            else {
                let msg = String(data: data ?? Data(), encoding: .utf8) ?? "Unknown error"
                completion(.failure(NSError(domain: "DeepSeek", code: 500,
                    userInfo: [NSLocalizedDescriptionKey: msg])))
                return
            }
            completion(.success(content))
        }.resume()
    }
}
