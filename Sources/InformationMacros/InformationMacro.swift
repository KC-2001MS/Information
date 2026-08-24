import SwiftCompilerPlugin
import Foundation
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import InformationStringKey

public struct InformationMacro: AccessorMacro {
    public static func expansion<
        Context: MacroExpansionContext,
        Declaration: DeclSyntaxProtocol
    >(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: Declaration,
        in context: Context
    ) throws -> [AccessorDeclSyntax] {
        // Get macro arguments
        guard let arguments = node.arguments?.as(LabeledExprListSyntax.self),
              let argument = arguments.first
        else {
            throw InformationMacroError.nonexistenceArgument
        }
        
        let value = argument.expression
        // Determination of constant or variable
        guard let variableDecl = declaration.as(VariableDeclSyntax.self) else {
            return []
        }
        
        let specifier = variableDecl.bindingSpecifier
        
        guard specifier.tokenKind == .keyword(.var) else {
            throw InformationMacroError.unavailableLet
        }
        // Determination of variable type
        guard let binding = variableDecl.bindings.first,
              let types = binding.typeAnnotation?.type
        else {
            throw InformationMacroError.unknown(message: "guard error")
        }
        
        var variableType: String = ""

        for token in types.tokens(viewMode: .all) {
            switch token.tokenKind {
            case .identifier(let identifier):
                variableType = identifier
            default:
                break
            }
        }

        guard variableType != "" else {
            throw InformationMacroError.unknownType
        }

        // Determine if variables are initialized
        for binding in variableDecl.bindings {
            if binding.initializer != nil {
                throw InformationMacroError.uninitializable
            }
        }

        // Known keys are validated against their documented value type
        guard InformationKeyValidator.validate(
            keyExpression: value,
            declaredType: types,
            in: context
        ) else {
            return []
        }

        // Optional types use the non-crashing accessor so missing keys return nil
        let isOptional = types.is(OptionalTypeSyntax.self)
            || types.as(IdentifierTypeSyntax.self)?.name.text == "Optional"

        let methodName = isOptional ? "getValueIfPresent" : "getValue"

        // get clause to be inserted
        let getAccessor: AccessorDeclSyntax =
              """
              get {
              return InformationValueManager.shared.\(raw: methodName)(key: \(raw: value.description))
              }
              """
        
        return [getAccessor]
    }
}

enum InformationMacroError: LocalizedError, CustomStringConvertible {
    public var description: String {
        switch self {
        case .nonexistenceArgument:
            return "Macro argument does not exist"
        case .uninitializable:
            return "Variables cannot be initialized"
        case .unavailableLet:
            return "Constants are not allowed"
        case .unknownType:
            return "unknownType error happened"
        case .unknown(let message):
            return "An unknown error has occurred: \(message)"
        }
    }
    
    case nonexistenceArgument
    case uninitializable
    case unavailableLet
    case unknownType
    case unknown(message: String)
}


@main
struct InformationPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        InformationMacro.self,
    ]
}
