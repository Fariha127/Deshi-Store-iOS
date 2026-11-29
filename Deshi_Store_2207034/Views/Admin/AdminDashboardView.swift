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
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                Text("Products (\(productsVM.products.count))")
                    .font(.headline)

                if productsVM.products.isEmpty {
                    Text("No products yet. Tap + to add your first product.")
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 8)
                }

                ForEach(productsVM.products) { product in
                    NavigationLink {
                        ProductFormView(mode: .edit(product))
                    } label: {
                        row(product)
                    }
                    .buttonStyle(.plain)
                }

                Text("Tap a product to edit it, change its photo or delete it.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
            .padding()
        }
        .background(Theme.background)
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
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}
