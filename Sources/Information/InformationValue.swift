//
//  InformationValue.swift
//  Information
//
//  Created by 茅根啓介 on 2024/12/25.
//

import Foundation

public protocol InformationValue {}

extension String: InformationValue {}
extension Int: InformationValue {}
extension Double: InformationValue {}
extension Float: InformationValue {}
extension Bool: InformationValue {}
extension Data: InformationValue {}
extension Array: InformationValue where Element: InformationValue {}
// Conformance is recursive: [String: Bool] conforms, so [String: [String: Bool]]
// conforms as well, letting nested values be requested as concrete types.
extension Dictionary: InformationValue where Key == String, Value: InformationValue {}
extension Date: InformationValue {}
