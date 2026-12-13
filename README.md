# SwiftCoding

Automatic `NSCoding` for Swift — encode and decode an `NSObject` subclass without writing per-property boilerplate. Properties are discovered at runtime and round-tripped through `NSCoder`.

## Requirements

- Swift 5.9+
- iOS 12+, macOS 10.14+, tvOS 12+, watchOS 5+
- `NSObject` subclasses only; properties must be `@objc dynamic var` so they can be set through key-value coding.

## Installing

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/mustafa/SwiftCoding.git", branch: "master")
]
```

Then `import SwiftCoding` where you use it.

### Manual

Just add `SwiftCoding/SwiftCoding.swift` to your project.

## Example

```swift
import SwiftCoding

@objc public class Book: NSObject, NSCoding {
    @objc dynamic var title: String?
    @objc dynamic var author: String?
    @objc dynamic var pageCount: NSNumber?
    @objc dynamic var categories: [String]?

    required init?(coder: NSCoder) {
        super.init()
        decodeCodableProperties(with: coder)
    }

    func encode(with coder: NSCoder) {
        encodeCodableProperties(with: coder)
    }
}

// Archive / unarchive as usual:
let data = try NSKeyedArchiver.archivedData(withRootObject: book, requiringSecureCoding: false)
let restored = try NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(data) as? Book
```

## How it works

`codableProperties()` walks the `Mirror` of the object (including superclasses), unwraps any `Optional`s, and returns every stored property by name. Encoding writes each value with the matching `NSCoder` method (`Int` / `Bool` / `Double` / `Float` directly, everything else as an object); decoding reads each value back and assigns it with key-value coding. `nil` properties are skipped on encode and left untouched on decode.

## Limitations

- Only stored properties on `NSObject` subclasses, exposed as `@objc dynamic var`.
- Pure Swift structs and enums cannot be handled — the library needs Objective-C runtime / KVC access.
- Secure coding (`NSSecureCoding`) is not supported; use `NSKeyedArchiver` with `requiringSecureCoding: false` as above.

## Contributing

Pull requests are welcome! Please keep the public API (`decodeCodableProperties(with:)` / `encodeCodableProperties(with:)`) stable.

## License

MIT — see [LICENSE](LICENSE).
