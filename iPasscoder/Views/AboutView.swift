//
//  AboutView.swift
//  iPasscoder
//
//  Created by Youssef Keram on 5/30/25.
//

import SwiftUI

struct HowToUseView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("iPasscoder")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.top, 8)

                Group {
                    Text("🔑 **Generate a Passcode**")
                        .font(.headline)
                    Text("""
Enter your desired passcode length and tap **Generate**. You can give your password a name and save it for later. Tap the password to copy it.
""")
                }

                Divider()

                Group {
                    Text("🔒 **Lock Icon Colors**")
                        .font(.headline)
                    HStack(spacing: 12) {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.gray)
                        Text("Very weak")
                    }
                    HStack(spacing: 12) {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.green)
                        Text("Weak")
                    }
                    HStack(spacing: 12) {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.yellow)
                        Text("Moderate")
                    }
                    HStack(spacing: 12) {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.red)
                        Text("Strong")
                    }
                    .padding(.bottom, 8)
                    Text("The color of the lock icon below your generated password shows its strength.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Divider()

                Group {
                    Text("💡 **Tips**")
                        .font(.headline)
                    Text("""
- **Long-press** to edit a saved password's name.
- **Swipe left** to delete saved passwords.
- Use the **Sort** button to organize your vault.
- Use Face ID to protect your password vault.
""")
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle("How to Use")
    }
}
