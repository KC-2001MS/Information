//
//  ToKeyPathMacro.swift
//  Information
//
//  Created by 茅根啓介 on 2024/12/25.
//

import SwiftCompilerPlugin
import Foundation
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct ToInformationStringKeyMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) -> ExprSyntax {
        guard let argument = node.arguments.first?.expression else {
            fatalError("compiler bug: the macro does not have any arguments")
        }
        let value: String = "\(argument)"

//        return "(\(argument), \(literal: argument.description))"
        if value.starts(with: ".") {
            // キーパス形式の場合 (.copyright のような場合)
            return "InformationStringKey(keyPath: \\InformationStringKey\(argument))"
        } else if value.starts(with: "\"") {
            // 文字列リテラルの場合 ("CFBundleIdentifier" のような場合)
            return "InformationStringKey(\(argument))"
        } else {
            // サポートされない形式の場合
            return "InformationStringKey()"
        }
    }
}

@main
struct ToInformationStringKeyPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        ToInformationStringKeyMacro.self,
    ]
}
