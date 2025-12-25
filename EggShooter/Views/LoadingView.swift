//
//  LoadingView.swift
//  EggShooter
//

import SwiftUI

struct LoadingView: View {
    @State private var progress: Double = 0.0
    @State private var navigateToHome = false
    @State private var progressBarOffset: CGFloat = -350

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    Image("MenuBackground")
                        .resizable()
                        .scaledToFill()
                        .frame(minWidth: geometry.size.width, minHeight: geometry.size.height + 100)
                        .ignoresSafeArea()

                    Image("Chicken1")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                        .scaleEffect(progress > 0.5 ? 1.05 : 1.0)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: progress)

                    VStack {
                        Spacer()

                        ZStack {
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.white)
                                .frame(width: 350, height: 50)

                            Image("ProgressBar")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 350, height: 50)
                                .offset(x: progressBarOffset)

                            Text("\(Int(progress * 100))%")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                                .shadow(color: .black.opacity(0.5), radius: 3, x: 0, y: 2)
                        }
                        .frame(width: 350, height: 50)
                        .clipShape(RoundedRectangle(cornerRadius: 25))
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.orange.opacity(0.8), lineWidth: 3)
                        )
                        .padding(.bottom, 100)
                    }
                }
                .ignoresSafeArea()
            }
            .onAppear {
                startLoading()
            }
            .navigationDestination(isPresented: $navigateToHome) {
                HomeView()
                    .navigationBarBackButtonHidden(true)
            }
        }
    }

    private func startLoading() {
        withAnimation(.linear(duration: 3.0)) {
            progressBarOffset = 0
        }

        Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { timer in
            if progress < 1.0 {
                progress += 0.01
            } else {
                timer.invalidate()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    navigateToHome = true
                }
            }
        }
    }
}
