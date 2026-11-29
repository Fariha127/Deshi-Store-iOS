import Foundation

@MainActor
final class AdminViewModel: ObservableObject {
    @Published private(set) var isWorking = false
    @Published var errorMessage: String?

    private let products = ProductService()

    /// Creates (existingID == nil) or updates a product.
    func save(draft: ProductDraft, existingID: String?) async -> Bool {
        errorMessage = nil
        if let problem = draft.validationError { errorMessage = problem; return false }
        isWorking = true
        defer { isWorking = false }
        do {
            if let existingID {
                try await products.update(id: existingID, with: draft)
                Log.confirmed("product updated: \(existingID)")
            } else {
                try await products.add(draft)
                Log.confirmed("product added: \(draft.name)")
            }
            return true
        } catch {
            Log.failed("save product \(draft.name)", error)
            errorMessage = error.userMessage
            return false
        }
    }

    func delete(_ product: Product) async {
        errorMessage = nil
        do {
            try await products.delete(id: product.id)
            Log.confirmed("product deleted: \(product.id)")
        } catch {
            Log.failed("delete product \(product.id)", error)
            errorMessage = error.userMessage
        }
    }
}
