//
//  VisualAnalysisView.swift
//  cangjie
//
//  Shows AI contextual analysis of scanned Chinese text.
//

import SwiftUI

struct VisualAnalysisView: View {
    let analysisText: String
    let detectedText: String
    @Environment(\.dismiss) private var dismiss
    @StateObject private var speech = ChineseSpeechSynthesizer()

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Detected text header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("DETECTED TEXT")
                                .font(.system(size: 9, weight: .semibold))
                                .kerning(1.5)
                                .foregroundColor(CJColors.inkMuteDynamic)

                            HStack {
                                Text(detectedText)
                                    .font(CJFont.hanSmall(22))
                                    .foregroundColor(CJColors.inkDynamic)
                                Spacer()
                                SpeakerButton(action: { speech.speak(detectedText) }, size: 30)
                            }
                        }
                        .padding(16)
                        .cjCard(cornerRadius: 14)

                        // AI Analysis
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 6) {
                                Text("仓")
                                    .font(CJFont.hanSmall(14))
                                    .foregroundColor(CJColors.vermillionDynamic)
                                Text("AI ANALYSIS")
                                    .font(.system(size: 9, weight: .semibold))
                                    .kerning(1.5)
                                    .foregroundColor(CJColors.inkMuteDynamic)
                            }

                            Text(analysisText)
                                .font(Font.custom("Georgia", size: 15))
                                .foregroundColor(CJColors.inkSoftDynamic)
                                .lineSpacing(4)
                        }
                        .padding(16)
                        .cjCard(cornerRadius: 14)
                    }
                    .padding(16)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Visual Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}
