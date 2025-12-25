//
//  HowToPlayView.swift
//  EggShooter
//

import SwiftUI

struct HowToPlayView: View {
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

                        VStack(spacing: h * 0.018) {
                            Image("HowToPlayText")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.5)
                                .padding(.top, h * 0.03)

                            ScrollView {
                                VStack(alignment: .leading, spacing: h * 0.015) {
                                    instructionRow(number: "1", text: "Aim by tapping where you want to shoot", screenWidth: w)
                                    instructionRow(number: "2", text: "Shoot eggs at the cluster above", screenWidth: w)
                                    instructionRow(number: "3", text: "Match 3+ same color eggs to pop", screenWidth: w)
                                    instructionRow(number: "4", text: "Floating eggs fall for bonus points", screenWidth: w)
                                    instructionRow(number: "5", text: "Clear eggs before danger line", screenWidth: w)
                                    instructionRow(number: "6", text: "Buy bonus eggs in shop!", screenWidth: w)

                                    Spacer().frame(height: h * 0.012)

                                    Text("Bonus Eggs:")
                                        .font(.system(size: w * 0.04, weight: .bold))
                                        .foregroundColor(.yellow)

                                    bonusEggRow(name: "Line", description: "Destroys row", screenWidth: w)
                                    bonusEggRow(name: "Bomb", description: "Explodes area", screenWidth: w)
                                    bonusEggRow(name: "Color", description: "Removes color", screenWidth: w)
                                }
                                .padding(.horizontal, w * 0.065)
                                .frame(maxWidth: w * 0.7)
                            }
                            .frame(height: h * 0.45)

                            Spacer()
                        }
                        .frame(maxWidth: w * 0.75)
                    }
                    .frame(height: h * 0.65)

                    Spacer()
                }
            }
            .ignoresSafeArea()
        }
        .navigationBarBackButtonHidden(true)
    }

    private func instructionRow(number: String, text: String, screenWidth: CGFloat) -> some View {
        HStack(alignment: .top, spacing: screenWidth * 0.025) {
            Text(number + ".")
                .font(.system(size: screenWidth * 0.04, weight: .bold))
                .foregroundColor(.orange)
                .frame(width: screenWidth * 0.05)

            Text(text)
                .font(.system(size: screenWidth * 0.035))
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func bonusEggRow(name: String, description: String, screenWidth: CGFloat) -> some View {
        HStack(spacing: screenWidth * 0.02) {
            Text("•")
                .foregroundColor(.orange)
            Text(name + ":")
                .font(.system(size: screenWidth * 0.035, weight: .semibold))
                .foregroundColor(.white)
            Text(description)
                .font(.system(size: screenWidth * 0.035))
                .foregroundColor(.white.opacity(0.8))
        }
    }
}
