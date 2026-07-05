//
// This source file is part of the Swift.org open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for Swift project authors
//

#if os(Linux) && !SWT_NO_IMAGE_ATTACHMENTS
extension _AttachableImageWrapper: Attachable, AttachableWrapper where Image: AttachableAsImage {
  /// Get the image format to use when encoding an image.
  ///
  /// - Parameters:
  ///   - preferredName: The preferred name of the image for which a format is
  ///     needed.
  ///
  /// - Returns: An instance of ``AttachableImageFormat`` describing a format
  ///   supported by the Linux image attachment adapter.
  ///
  /// This function is not part of the public interface of the testing library.
  private func _imageFormat(forPreferredName preferredName: String) -> AttachableImageFormat {
    if let imageFormat {
      // The developer explicitly specified a format.
      return imageFormat
    }

    switch preferredName._imageAttachmentPathExtension {
    case "jpg", "jpeg":
      return .jpeg
    case "png":
      return .png
    default:
      return .png
    }
  }

  /// @Metadata {
  ///   @Available(Swift, introduced: 6.3)
  ///   @Available(Xcode, introduced: 26.4)
  /// }
  public func withUnsafeBytes<R>(for attachment: borrowing Attachment<_AttachableImageWrapper>, _ body: (UnsafeRawBufferPointer) throws -> R) throws -> R {
    let imageFormat = _imageFormat(forPreferredName: attachment.preferredName)
    return try wrappedValue.withUnsafeBytes(as: imageFormat, body)
  }

  /// @Metadata {
  ///   @Available(Swift, introduced: 6.3)
  ///   @Available(Xcode, introduced: 26.4)
  /// }
  public borrowing func preferredName(for attachment: borrowing Attachment<_AttachableImageWrapper>, basedOn suggestedName: String) -> String {
    let imageFormat = _imageFormat(forPreferredName: suggestedName)
    if suggestedName._hasPathExtension(for: imageFormat) {
      return suggestedName
    }
    return "\(suggestedName).\(imageFormat._preferredPathExtensionForLinux)"
  }
}

private extension AttachableImageFormat {
  var _preferredPathExtensionForLinux: String {
    if self == .jpeg {
      return "jpeg"
    }
    return "png"
  }
}

private extension String {
  var _imageAttachmentPathExtension: String? {
    guard let dotIndex = lastIndex(of: ".") else {
      return nil
    }
    let extensionStartIndex = index(after: dotIndex)
    guard extensionStartIndex < endIndex else {
      return nil
    }
    return self[extensionStartIndex...].lowercased()
  }

  func _hasPathExtension(for imageFormat: AttachableImageFormat) -> Bool {
    switch (imageFormat, _imageAttachmentPathExtension) {
    case (.png, "png"), (.jpeg, "jpg"), (.jpeg, "jpeg"):
      return true
    default:
      return false
    }
  }
}
#endif
