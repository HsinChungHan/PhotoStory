//
//  CanvasSetupView.swift
//  PhotoStroy
//
//  第一步：讓使用者選擇畫布方向，再進入 Widget Grid 編輯
//

import SwiftUI
import PhotoStoryCanvasOutput
import ComposableArchitecture

struct CanvasSetupView: View {
    let store: StoreOf<CanvasOutputFeature>
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 24) {
                Text("選擇畫布方向")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("畫布方向將決定輸出的比例與預覽樣式")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                CanvasOrientationPicker(store: store)
                    .padding(.horizontal, 24)

                VStack(alignment: .leading, spacing: 8) {
                    Text("照片方向")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    PhotoOrientationPicker(store: store)
                }
                .padding(.horizontal, 24)
            }

            Spacer()

            Button(action: onContinue) {
                Text("開始編輯")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    CanvasSetupView(
        store: Store(initialState: CanvasOutputFeature.State()) { CanvasOutputFeature() },
        onContinue: {}
    )
}
