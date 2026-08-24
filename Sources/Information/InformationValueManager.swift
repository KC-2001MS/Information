//
//  InformationValueManager.swift
//  Information
//
//  Created by 茅根啓介 on 2024/12/25.
//

import Foundation
import InformationStringKey

public class InformationValueManager {
    public nonisolated(unsafe) static let shared = InformationValueManager()

    /// Returns the value for `key`, stopping the program if the key does not exist
    /// or does not match the requested type.
    ///
    /// Nested values are requested as concrete types as well, such as
    /// `[String: [String: Bool]]` for a dictionary of dictionaries.
    public func getValue<I: InformationValue, Scope>(key: InformationStringKey<Scope>, bundle: Bundle = .main) -> I {
        guard let value: I = getValueIfPresent(key: key, bundle: bundle) else {
            fatalError("Value not found for key: \(key.key)")
        }
        return value
    }

    /// Returns the value for `key`, or `nil` if the key does not exist or does not
    /// match the requested type.
    public func getValueIfPresent<I: InformationValue, Scope>(key: InformationStringKey<Scope>, bundle: Bundle = .main) -> I? {
        let localizedValue: I? = bundle.localizedInfoDictionary.flatMap {
            getValueIfPresent(key: key, in: $0)
        }
        let unlocalizedValue: I? = bundle.infoDictionary.flatMap {
            getValueIfPresent(key: key, in: $0)
        }
        return localizedValue ?? unlocalizedValue
    }

    /// Returns the value for `key` in `dictionary`, traversing nested dictionaries and arrays.
    public func getValueIfPresent<I: InformationValue, Scope>(key: InformationStringKey<Scope>, in dictionary: [String: Any]) -> I? {
        var current: Any = dictionary
        for component in key.components {
            switch component {
            case .key(let key):
                guard let dictionary = current as? [String: Any],
                      let value = dictionary[key]
                else {
                    return nil
                }
                current = value
            case .index(let index):
                guard let array = current as? [Any],
                      array.indices.contains(index)
                else {
                    return nil
                }
                current = array[index]
            }
        }
        return current as? I
    }
}
