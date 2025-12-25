//
//  ProfileView.swift
//  EggShooter
//

import SwiftUI

struct ProfileView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ProfileViewModel()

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
                            .frame(width: w * 0.88, height: h * 0.52)

                        VStack(spacing: h * 0.012) {
                            Image("ProfileText")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.4)
                                .padding(.top, h * 0.02)

                            ZStack(alignment: .bottomTrailing) {
                                Button(action: viewModel.onAvatarTapped) {
                                    ZStack {
                                        Image("LevelButton")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: h * 0.15, height: h * 0.15)

                                        Image(viewModel.avatarImages[viewModel.selectedAvatar])
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: h * 0.1, height: h * 0.1)
                                    }
                                }

                                ZStack {
                                    RoundedRectangle(cornerRadius: w * 0.015)
                                        .fill(Color.green)
                                        .frame(width: w * 0.07, height: w * 0.07)

                                    Image(systemName: "pencil")
                                        .font(.system(size: w * 0.035, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .offset(x: -w * 0.025, y: -w * 0.025)
                            }

                            ProfileInputField(
                                placeholder: "USERNAME",
                                text: $viewModel.playerName,
                                isEditing: $viewModel.isEditingName,
                                screenWidth: w
                            )
                            .frame(maxWidth: w * 0.65)

                            ProfileInputField(
                                placeholder: "EMAIL",
                                text: $viewModel.playerEmail,
                                isEditing: $viewModel.isEditingEmail,
                                screenWidth: w
                            )
                            .frame(maxWidth: w * 0.65)

                            Spacer()
                        }
                    }
                    .frame(height: h * 0.52)

                    Spacer().frame(height: h * 0.02)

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

                    Spacer()
                }

                if viewModel.showingSaveConfirmation {
                    saveConfirmationOverlay
                }
            }
            .ignoresSafeArea()
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.loadProfile()
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }

    private var saveConfirmationOverlay: some View {
        VStack {
            Text("Profile Saved!")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.green.opacity(0.9))
                )
        }
        .transition(.scale.combined(with: .opacity))
    }
}

struct ProfileInputField: View {
    let placeholder: String
    @Binding var text: String
    @Binding var isEditing: Bool
    var screenWidth: CGFloat = 390

    var body: some View {
        let fieldHeight: CGFloat = screenWidth * 0.13
        let fontSize: CGFloat = screenWidth * 0.04

        Image("LeaderboardField")
            .resizable()
            .scaledToFit()
            .frame(height: fieldHeight)
            .overlay(
                HStack {
                    if isEditing {
                        TextField(placeholder, text: $text)
                            .font(.system(size: fontSize, weight: .semibold))
                            .foregroundColor(.white)
                    } else {
                        Text(text.isEmpty ? placeholder : text)
                            .font(.system(size: fontSize, weight: .semibold))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    Button(action: {
                        isEditing.toggle()
                    }) {
                        Image(systemName: "pencil")
                            .font(.system(size: fontSize))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.horizontal, screenWidth * 0.04)
            )
    }
}
