//
//  PaywallView.swift
//  Lingo Echo
//
//  Created by Jim Washkau on 2/14/26.
//

import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject private var premiumManager: PremiumManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 10) {
                    Image(systemName: "star.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.green)
                    Text("LingoEcho Premium")
                        .font(.title2.bold())
                    Text("Unlock the full phrase library and remove ads.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 12) {
                    FeatureRow(text: "Unlimited phrase packs: Travel, Medical, Transportation, Business")
                    FeatureRow(text: "Ad-free experience")
                }
                .padding(.horizontal, 24)

                VStack(spacing: 10) {
                    Text(priceText)
                        .font(.title3.bold())

                    Button {
                        Task { await premiumManager.purchaseMonthly() }
                    } label: {
                        Text("Start Monthly Subscription")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(premiumManager.monthlyProduct == nil || premiumManager.isLoading)

                    Button("Restore Purchases") {
                        Task { await premiumManager.restorePurchases() }
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 24)

                Spacer()
            }
            .padding(.top, 24)
            .navigationTitle("Premium")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onChange(of: premiumManager.isPremium) { _, isPremium in
                if isPremium { dismiss() }
            }
        }
    }

    private var priceText: String {
        if let product = premiumManager.monthlyProduct {
            return "\(product.displayPrice) / month"
        }
        return "$4.99 / month"
    }
}

private struct FeatureRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text(text)
                .font(.body)
        }
    }
}

#Preview {
    PaywallView()
        .environmentObject(PremiumManager())
}
