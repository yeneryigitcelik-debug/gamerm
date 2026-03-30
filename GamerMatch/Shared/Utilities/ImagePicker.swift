import PhotosUI
import SwiftUI

// MARK: - Fotograf secici
// PHPicker API'sini SwiftUI ile kullanmak icin UIViewControllerRepresentable wrapper.

struct ImagePicker: UIViewControllerRepresentable {

    /// Secilen fotograflarin yazilacagi binding
    @Binding var selectedImages: [UIImage]

    /// Maksimum secim sayisi (varsayilan 1)
    var maxSelection: Int = 1

    // MARK: - UIViewControllerRepresentable

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.selectionLimit = maxSelection
        configuration.filter = .images
        configuration.preferredAssetRepresentationMode = .current

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(
        _ uiViewController: PHPickerViewController,
        context: Context
    ) {
        // Guncelleme gerekmiyor
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    // MARK: - Coordinator

    class Coordinator: NSObject, PHPickerViewControllerDelegate {

        private let parent: ImagePicker

        init(parent: ImagePicker) {
            self.parent = parent
        }

        func picker(
            _ picker: PHPickerViewController,
            didFinishPicking results: [PHPickerResult]
        ) {
            // Secim iptal edildiyse veya bos ise dismiss et
            guard !results.isEmpty else {
                picker.dismiss(animated: true)
                return
            }

            var loadedImages: [UIImage] = []
            let group = DispatchGroup()

            for result in results {
                guard result.itemProvider.canLoadObject(ofClass: UIImage.self) else {
                    continue
                }

                group.enter()
                result.itemProvider.loadObject(ofClass: UIImage.self) { object, error in
                    defer { group.leave() }
                    if let image = object as? UIImage {
                        loadedImages.append(image)
                    }
                }
            }

            group.notify(queue: .main) { [weak self] in
                self?.parent.selectedImages = loadedImages
                picker.dismiss(animated: true)
            }
        }
    }
}
