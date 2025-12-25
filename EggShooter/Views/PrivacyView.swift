//
//  PrivacyView.swift
//  EggShooter
//

import SwiftUI

struct PrivacyView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                Image("MenuBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(minWidth: w, minHeight: h + 100)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        Button(action: {
                            AudioManager.shared.vibrate(.light)
                            dismiss()
                        }) {
                            Image("BackButton")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.15, height: w * 0.15)
                        }

                        Spacer()
                    }
                    .padding(.horizontal, w * 0.05)
                    .padding(.top, h * 0.06)

                    Spacer()

                    ZStack {
                        Image("PurpleField")
                            .resizable()
                            .frame(width: w * 0.88, height: h * 0.65)

                        VStack(spacing: h * 0.025) {
                            Image("PrivacyPolicyText")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.5)
                                .padding(.top, h * 0.035)

                            Text("Text")
                                .font(.system(size: w * 0.04))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .padding(.horizontal, w * 0.065)

                            Spacer()
                        }
                    }
                    .frame(height: h * 0.65)

                    Spacer()
                }
            }
            .ignoresSafeArea()
        }
        .navigationBarBackButtonHidden(true)
    }
}
