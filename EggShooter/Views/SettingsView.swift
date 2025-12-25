//
//  SettingsView.swift
//  EggShooter
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = SettingsViewModel()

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
                            viewModel.onBackTapped()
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
                            .frame(width: w * 0.88, height: h * 0.42)

                        VStack(spacing: h * 0.025) {
                            Image("SettingsText")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.35)
                                .padding(.top, h * 0.025)

                            Spacer().frame(height: h * 0.015)

                            VStack(spacing: h * 0.018) {
                                HStack {
                                    Image("SoundText")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.17)

                                    Spacer()

                                    Toggle("", isOn: $viewModel.soundEnabled)
                                        .labelsHidden()
                                        .tint(.green)
                                }
                                .padding(.horizontal, w * 0.1)

                                HStack {
                                    Image("NotificationText")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.38)

                                    Spacer()

                                    Toggle("", isOn: $viewModel.notificationsEnabled)
                                        .labelsHidden()
                                        .tint(.green)
                                }
                                .padding(.horizontal, w * 0.1)

                                HStack {
                                    Image("VibrationText")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: w * 0.25)

                                    Spacer()

                                    Toggle("", isOn: $viewModel.vibrationEnabled)
                                        .labelsHidden()
                                        .tint(.green)
                                }
                                .padding(.horizontal, w * 0.1)
                            }

                            Spacer()
                        }
                    }
                    .frame(height: h * 0.42)

                    Spacer().frame(height: h * 0.03)

                    Button(action: {
                        viewModel.onSaveTapped {
                            dismiss()
                        }
                    }) {
                        Image("ButtonBackground")
                            .resizable()
                            .scaledToFit()
                            .frame(width: w * 0.6)
                            .overlay(
                                Image("SaveText")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: w * 0.25)
                            )
                    }
                    .padding(.bottom, h * 0.04)

                    Spacer()
                }
            }
            .ignoresSafeArea()
        }
        .navigationBarBackButtonHidden(true)
    }
}
