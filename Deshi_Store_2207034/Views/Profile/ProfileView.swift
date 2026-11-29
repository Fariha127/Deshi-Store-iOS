import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var auth: AuthViewModel
    @EnvironmentObject private var favourites: FavouritesViewModel
    @State private var confirmLogout = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    header

                    VStack(spacing: 0) {
                        HStack {
                            Text("Saved favourites")
                            Spacer()
                            Text("\(favourites.favourites.count)").foregroundStyle(.secondary)
                        }
                        .padding(14)
                        Divider()
                        Button {
                            Task { await auth.sendPasswordReset() }
                        } label: {
                            HStack {
                                Text("Send password reset email")
                                Spacer()
                            }
                            .padding(14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .cardStyle()

                    if auth.isAdmin {
                        NavigationLink {
                            AdminDashboardView()
                        } label: {
                            HStack {
                                Label("Admin Dashboard", systemImage: "slider.horizontal.3")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .cardStyle()
                    }

                    if let message = auth.infoMessage { InfoBanner(message: message) }
                    if let message = auth.errorMessage { ErrorBanner(message: message) }

                    Button(role: .destructive) {
                        confirmLogout = true
                    } label: {
                        Text("Log Out")
                            .frame(maxWidth: .infinity)
                            .padding(14)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.red)
                    .cardStyle()
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Profile")
            .onAppear { auth.infoMessage = nil; auth.errorMessage = nil }
            .confirmationDialog("Log out of Deshi Store?", isPresented: $confirmLogout, titleVisibility: .visible) {
                Button("Log Out", role: .destructive) { auth.logout() }
            }
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            Text((auth.currentUser?.name ?? "?").initials)
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(width: 60, height: 60)
                .background(Theme.green, in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(auth.currentUser?.name ?? "").font(.headline)
                Text(auth.currentUser?.email ?? "").font(.subheadline).foregroundStyle(.secondary)
                if auth.isAdmin {
                    Text("ADMIN")
                        .font(.caption2.bold())
                        .foregroundStyle(Theme.green)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(Theme.greenSoft, in: Capsule())
                }
            }
            Spacer()
        }
        .padding(14)
        .cardStyle()
    }
}
