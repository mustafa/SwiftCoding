//
//  SwiftCoding.swift
//  SwiftCoding
//
//  Created by Mustafa Furniturewala on 5/10/15.
//  Copyright (c) 2015 Mustafa Furniturewala. All rights reserved.
//  MIT License — see LICENSE.
//

import Foundation

/// Automatic `NSCoding` support for `NSObject` subclasses.
///
/// Adopt `NSCoding` in your class and forward the two required methods to the
/// helpers below. All stored properties exposed to Objective-C
/// (`@objc dynamic var`) are encoded and decoded automatically using runtime
/// introspection — no per-property boilerplate.
///
/// ```swift
/// @objc public class Book: NSObject, NSCoding {
///     @objc dynamic var title: String?
///     @objc dynamic var author: String?
///     @objc dynamic var pageCount: NSNumber?
///
///     required init?(coder: NSCoder) {
///         super.init()
///         decodeCodableProperties(with: coder)
///     }
///
///     func encode(with coder: NSCoder) {
///         encodeCodableProperties(with: coder)
///     }
/// }
/// ```
///
/// Limitations:
/// - Only `NSObject` subclasses, with properties exposed as `@objc dynamic var`.
/// - Value-type properties (`Int`, `Bool`, `Double`, …) are bridged through `NSNumber`.
/// - `nil` properties are skipped on encode and left untouched on decode.
extension NSObject {

    /// All codable stored properties, keyed by name (including superclasses).
    func codableProperties() -> [String: Any?] {
        var properties = [String: Any?]()
        var mirror: Mirror? = Mirror(reflecting: self)
        while let current = mirror {
            for child in current.children {
                guard let name = child.label else { continue }
                properties[name] = unwrap(child.value)
            }
            mirror = current.superclassMirror
        }
        return properties
    }

    /// Unwraps an `Optional` value; returns `nil` for `Optional.none`.
    func unwrap(_ any: Any) -> Any? {
        let mirror = Mirror(reflecting: any)
        guard mirror.displayStyle == .optional else { return any }
        guard let child = mirror.children.first else { return nil }
        return child.value
    }

    /// Decodes all codable properties from `coder` and assigns them via KVC.
    /// Call from `init?(coder:)`. Keys that were not encoded (i.e. `nil`
    /// properties) are left at their initialized value.
    public func decodeCodableProperties(with coder: NSCoder) {
        for (key, _) in codableProperties() {
            guard let object = coder.decodeObject(forKey: key) else { continue }
            setValue(object, forKey: key)
        }
    }

    /// Encodes all codable properties into `coder`.
    /// Call from `encode(with:)`.
    public func encodeCodableProperties(with coder: NSCoder) {
        for (key, value) in codableProperties() {
            guard let value = value else { continue } // nil: nothing to encode
            switch value {
            case let int as Int:
                coder.encode(int, forKey: key)
            case let bool as Bool:
                coder.encode(bool, forKey: key)
            case let double as Double:
                coder.encode(double, forKey: key)
            case let float as Float:
                coder.encode(float, forKey: key)
            case let object as AnyObject:
                coder.encode(object, forKey: key)
            default:
                break
            }
        }
    }
}
