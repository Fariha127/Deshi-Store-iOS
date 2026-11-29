import SwiftUI

/// The UI check below is only a convenience. Real protection comes from Firestore
/// security rules, which reject product writes from non-admin accounts.
struct AdminDashboardView: View {
    @EnvironmentObject private var auth: AuthViewModel
    @EnvironmentObject private var productsVM: ProductsViewModel

    var body: some View {
        Group {
            if auth.isAdmin { content }
            else {
                EmptyStateView(icon: "lock.fill", title: "Admins only",
                               message: "Your account doesn't have permission to manage products.")
            }
        }
        .navigationTitle("Admin Dashboard")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var content: some View {
        List {
            Section {
                if productsVM.products.isEmpty {
                    Text("No products yet. Tap + to add your first product.")
                        .foregroundStyle(.secondary)
                }
                ForEach(productsVM.products) { product in
                    NavigationLink {
                        ProductFormView(mode: .edit(product))
                    } label: {
                        row(product)
                    }
                }
            } header: {
                Text("Products (\(productsVM.products.count))")
            } footer: {
                Text("Tap a product to edit it, change its photo or delete it.")
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink { ProductFormView(mode: .add) } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Add product")
            }
        }
    }

    private func row(_ product: Product) -> some View {
        HStack(spacing: 12) {
            ProductPhoto(product: product)
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                Text(product.name).font(.subheadline.weight(.semibold))
                Text("\(product.brand) · \(product.price.takaString)")
                    .font(.caption).foregroundStyle(.secondary)
                Text(product.category)
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
    }
}
