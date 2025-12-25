//
//  ShopView.swift
//  EggShooter
//

import SwiftUI

struct ShopView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ShopViewModel()

    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                Image("ShopBackground")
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

                        CoinCounter(coins: viewModel.coins, screenWidth: w)
                    }
                    .padding(.horizontal, w * 0.05)
                    .padding(.top, h * 0.06)

                    Spacer().frame(height: h * 0.02)

                    Text("Shop")
                        .font(.system(size: w * 0.09, weight: .bold))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 2)

                    Spacer().frame(height: h * 0.02)

                    Text("Bonus Eggs")
                        .font(.system(size: w * 0.045, weight: .semibold))
                        .foregroundColor(.yellow)

                    ScrollView {
                        VStack(spacing: h * 0.015) {
                            ForEach(EggType.bonusEggs, id: \.rawValue) { eggType in
                                ShopItemView(
                                    eggType: eggType,
                                    isPurchased: viewModel.isPurchased(eggType),
                                    canAfford: viewModel.canAfford(eggType),
                                    screenWidth: w
                                ) {
                                    viewModel.purchaseEgg(eggType)
                                }
                            }
                        }
                        .padding(.horizontal, w * 0.05)
                        .padding(.top, h * 0.01)
                    }
                    .frame(height: h * 0.55)

                    Spacer()
                }

                if viewModel.showPurchaseAlert {
                    purchaseAlertOverlay
                }
            }
            .ignoresSafeArea()
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.loadShopData()
        }
    }

    private var purchaseAlertOverlay: some View {
        VStack {
            Text(viewModel.alertMessage)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(viewModel.isAlertSuccess ? Color.green.opacity(0.9) : Color.red.opacity(0.9))
                )
        }
        .transition(.scale.combined(with: .opacity))
    }
}

struct ShopItemView: View {
    let eggType: EggType
    let isPurchased: Bool
    let canAfford: Bool
    var screenWidth: CGFloat = 390
    let action: () -> Void

    var body: some View {
        let itemHeight: CGFloat = screenWidth * 0.3
        let circleSize: CGFloat = screenWidth * 0.18
        let eggIconSize: CGFloat = screenWidth * 0.13

        ZStack {
            RoundedRectangle(cornerRadius: screenWidth * 0.05)
                .fill(
                    LinearGradient(
                        colors: [Color.purple.opacity(0.7), Color.purple.opacity(0.5)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: itemHeight)
                .overlay(
                    RoundedRectangle(cornerRadius: screenWidth * 0.05)
                        .stroke(isPurchased ? Color.green : Color.orange, lineWidth: 3)
                )

            HStack(spacing: screenWidth * 0.04) {
                ZStack {
                    Circle()
                        .fill(eggType.color.opacity(0.3))
                        .frame(width: circleSize, height: circleSize)

                    Image(eggType.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: eggIconSize, height: eggIconSize)
                        .colorMultiply(eggType.color)
                }

                VStack(alignment: .leading, spacing: screenWidth * 0.012) {
                    Text(eggType.name)
                        .font(.system(size: screenWidth * 0.045, weight: .bold))
                        .foregroundColor(.white)

                    Text(eggType.description)
                        .font(.system(size: screenWidth * 0.03))
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack {
                    if isPurchased {
                        Text("OWNED")
                            .font(.system(size: screenWidth * 0.035, weight: .bold))
                            .foregroundColor(.green)
                            .padding(.horizontal, screenWidth * 0.03)
                            .padding(.vertical, screenWidth * 0.015)
                            .background(
                                RoundedRectangle(cornerRadius: screenWidth * 0.025)
                                    .fill(Color.green.opacity(0.2))
                            )
                    } else {
                        Button(action: action) {
                            HStack(spacing: 4) {
                                Image("Coin")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: screenWidth * 0.05, height: screenWidth * 0.05)

                                Text("\(eggType.price)")
                                    .font(.system(size: screenWidth * 0.035, weight: .bold))
                                    .foregroundColor(canAfford ? .white : .red)
                            }
                            .padding(.horizontal, screenWidth * 0.03)
                            .padding(.vertical, screenWidth * 0.02)
                            .background(
                                RoundedRectangle(cornerRadius: screenWidth * 0.025)
                                    .fill(canAfford ? Color.orange : Color.gray.opacity(0.5))
                            )
                        }
                        .disabled(!canAfford)
                    }
                }
            }
            .padding(.horizontal, screenWidth * 0.04)
        }
    }
}
