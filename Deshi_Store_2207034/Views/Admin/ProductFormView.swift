import SwiftUI
import PhotosUI

enum ProductFormMode {
    case add
    case edit(Product)
}

/// Used for both "Add Product" and "Edit Product".
struct ProductFormView: View {
    let mode: ProductFormMode
    @Environment(\.dismiss) private var dismiss
    @StateObject private var admin = AdminViewModel()

    @State private var name = ""
    @State private var brand = ""
    @State private var category = ProductCategory.foodSnacks.rawValue
    @State private var priceText = ""
    @State private var country = "Bangladesh"
    @State private var details = ""
    @State private var imageURL = ""
    @State private var imageData = ""            // base64 JPEG
    @State private var previewImage: UIImage?
    @State private var pickerItem: PhotosPickerItem?
    @State private var isLoadingPhoto = false
    @State private var photoError: String?
    @State private var showDeleteConfirm = false

    private var existingID: String? {
        if case .edit(let product) = mode { return product.id }
        return nil
    }
    private var hasPhoto: Bool { previewImage != nil || !imageURL.isEmpty }
    private var editingProduct: Product? {
        if case .edit(let product) = mode { return product }
        return nil
    }

    init(mode: ProductFormMode) {
        self.mode = mode
        if case .edit(let p) = mode {
            _name = State(initialValue: p.name)
            _brand = State(initialValue: p.brand)
            _category = State(initialValue: p.category)
            _priceText = State(initialValue: p.price.formatted(.number.locale(Locale(identifier: "en_US")).grouping(.never).precision(.fractionLength(0...2))))
            _country = State(initialValue: p.countryOfOrigin)
            _details = State(initialValue: p.description)
            _imageURL = State(initialValue: p.imageURL)
            _imageData = State(initialValue: p.imageData)
        }
    }

    private var categoryOptions: [String] {
        var options = ProductCategory.allCases.map(\.rawValue)
        if !options.contains(category) { options.append(category) }
        return options
    }

    var body: some View {
        Form {
            Section("Basics") {
                TextField("Product name", text: $name)
                TextField("Brand", text: $brand)
                Picker("Category", selection: $category) {
                    ForEach(categoryOptions, id: \.self) { Text($0).tag($0) }
                }
                HStack {
                    Text("৳")
                    TextField("Price (BDT)", text: $priceText).keyboardType(.decimalPad)
                }
                TextField("Country of origin", text: $country)
            }

            Section("Description") {
                TextEditor(text: $details).frame(minHeight: 110)
            }

            Section {
                ZStack {
                    if let previewImage {
                        Image(uiImage: previewImage).resizable().scaledToFill()
                    } else {
                        ProductImageView(urlString: imageURL)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 200)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12))

                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Label(hasPhoto ? "Change photo" : "Choose photo from device",
                          systemImage: "photo.on.rectangle")
                }
                if isLoadingPhoto { ProgressView() }
                if hasPhoto {
                    Button("Remove photo", role: .destructive) {
                        imageURL = ""
                        imageData = ""
                        previewImage = nil
                        pickerItem = nil
                    }
                }
                if let photoError { ErrorBanner(message: photoError) }
            } header: {
                Text("Photo")
            } footer: {
                Text("The photo is resized and saved with the product.")
            }

            if let message = admin.errorMessage {
                Section { ErrorBanner(message: message) }.listRowBackground(Color.clear)
            }

            Section {
                Button {
                    Task { await save() }
                } label: {
                    if admin.isWorking { ProgressView().tint(.white) }
                    else { Text(existingID == nil ? "Add Product" : "Save Changes") }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(admin.isWorking || isLoadingPhoto)
            }
            .listRowBackground(Color.clear)
        }
        .navigationTitle(existingID == nil ? "Add Product" : "Edit Product")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if editingProduct != nil {
                    Button(role: .destructive) { showDeleteConfirm = true } label: {
                        Image(systemName: "trash")
                    }
                    .accessibilityLabel("Delete product")
                }
            }
        }
        .alert("Delete this product?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                guard let product = editingProduct else { return }
                Task {
                    await admin.delete(product)
                    if admin.errorMessage == nil { dismiss() }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the product for everyone. This can't be undone.")
        }
        .onAppear {
            if previewImage == nil, !imageData.isEmpty, let data = Data(base64Encoded: imageData) {
                previewImage = UIImage(data: data)
            }
        }
        .onChange(of: pickerItem) { item in
            guard let item else { return }
            Task { await loadPhoto(item) }
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem) async {
        isLoadingPhoto = true
        photoError = nil
        defer { isLoadingPhoto = false }
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data),
                  let jpeg = image.resizedJPEG(maxDimension: 700, quality: 0.6) else {
                photoError = "Couldn't read that photo. Try another one."
                return
            }
            imageData = jpeg.base64EncodedString()
            imageURL = ""
            previewImage = UIImage(data: jpeg)
        } catch {
            photoError = error.localizedDescription
        }
    }

    private func save() async {
        let price = Double(priceText.replacingOccurrences(of: ",", with: "").trimmed) ?? 0
        let draft = ProductDraft(name: name, brand: brand, category: category, price: price,
                                 countryOfOrigin: country, description: details,
                                 imageURL: imageURL, imageData: imageData)
        if await admin.save(draft: draft, existingID: existingID) {
            dismiss()
        }
    }
}
