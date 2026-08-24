import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest
import Information
import InformationStringKey

// Macro implementations build for the host, so the corresponding module is not available when cross-compiling. Cross-compiled tests may still make use of the macro itself in end-to-end tests.
#if canImport(InformationMacros)
import InformationMacros

let testMacros: [String: Macro.Type] = [
    "Information": InformationMacro.self,
]
#endif

final class InformationMacroTests: XCTestCase {
    func testMacroExpansion() throws {
        #if canImport(InformationMacros)
        assertMacroExpansion(
            """
            @Information(.copyright) var copyright: String
            """,
            expandedSource: """
            var copyright: String {
                get {
                    return InformationValueManager.shared.getValue(key: .copyright)
                }
            }
            """,
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testMacroExpansionWithOptionalType() throws {
        #if canImport(InformationMacros)
        assertMacroExpansion(
            """
            @Information(.displayName) var displayName: String?
            """,
            expandedSource: """
            var displayName: String? {
                get {
                    return InformationValueManager.shared.getValueIfPresent(key: .displayName)
                }
            }
            """,
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testMacroDiagnosesTypeMismatch() throws {
        #if canImport(InformationMacros)
        assertMacroExpansion(
            """
            @Information(.copyright) var copyright: Int
            """,
            expandedSource: """
            var copyright: Int
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "Key 'copyright' holds a value of type 'String', but the property is declared as 'Int'",
                    line: 1,
                    column: 14
                )
            ],
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testMacroDiagnosesLiteralTypeMismatch() throws {
        #if canImport(InformationMacros)
        assertMacroExpansion(
            """
            @Information("NSAppTransportSecurity.NSAllowsArbitraryLoads") var loads: String?
            """,
            expandedSource: """
            var loads: String?
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "Key 'NSAllowsArbitraryLoads' holds a value of type 'Bool', but the property is declared as 'String'",
                    line: 1,
                    column: 14
                )
            ],
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testMacroDiagnosesNestingUnderValueKey() throws {
        #if canImport(InformationMacros)
        assertMacroExpansion(
            """
            @Information("NSHumanReadableCopyright.Something") var value: String?
            """,
            expandedSource: """
            var value: String?
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'NSHumanReadableCopyright' is not a dictionary or array, so it cannot contain nested keys",
                    line: 1,
                    column: 14
                )
            ],
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testMacroExpansionWithNestedKey() throws {
        #if canImport(InformationMacros)
        assertMacroExpansion(
            """
            @Information(.appTransportSecurity.allowsArbitraryLoads) var allowsArbitraryLoads: Bool?
            """,
            expandedSource: """
            var allowsArbitraryLoads: Bool? {
                get {
                    return InformationValueManager.shared.getValueIfPresent(key: .appTransportSecurity.allowsArbitraryLoads)
                }
            }
            """,
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }
}

final class InformationStringKeyTests: XCTestCase {
    func testSingleKey() {
        let key: InformationStringKey<CustomScope> = "CFBundleIdentifier"
        XCTAssertEqual(key.components, [.key("CFBundleIdentifier")])
        XCTAssertEqual(key.key, "CFBundleIdentifier")
    }

    func testLiteralNestedKey() {
        let key: InformationStringKey<CustomScope> = "NSAppTransportSecurity.NSAllowsArbitraryLoads"
        XCTAssertEqual(
            key.components,
            [.key("NSAppTransportSecurity"), .key("NSAllowsArbitraryLoads")]
        )
    }

    func testLiteralNestedKeyWithIndex() {
        let key: InformationStringKey<CustomScope> = "CFBundleURLTypes[0].CFBundleURLSchemes"
        XCTAssertEqual(
            key.components,
            [.key("CFBundleURLTypes"), .index(0), .key("CFBundleURLSchemes")]
        )
    }

    func testLiteralKeyContainingDots() {
        let key: InformationStringKey<CustomScope> = "NSAppTransportSecurity.NSExceptionDomains[example.com].NSIncludesSubdomains"
        XCTAssertEqual(
            key.components,
            [
                .key("NSAppTransportSecurity"),
                .key("NSExceptionDomains"),
                .key("example.com"),
                .key("NSIncludesSubdomains")
            ]
        )
    }

    func testChainedKey() {
        let key: InformationStringKey<ValueScope> = .appTransportSecurity.allowsArbitraryLoads
        XCTAssertEqual(
            key.components,
            [.key("NSAppTransportSecurity"), .key("NSAllowsArbitraryLoads")]
        )
        XCTAssertEqual(key.key, "NSAppTransportSecurity.NSAllowsArbitraryLoads")
    }

    func testSubscriptChaining() {
        let key: InformationStringKey<ValueScope> = .urlTypes[0].urlSchemes
        XCTAssertEqual(
            key.components,
            [.key("CFBundleURLTypes"), .index(0), .key("CFBundleURLSchemes")]
        )

        let domainKey: InformationStringKey<ValueScope> = .appTransportSecurity.exceptionDomains["example.com"].includesSubdomains
        XCTAssertEqual(
            domainKey.components,
            [
                .key("NSAppTransportSecurity"),
                .key("NSExceptionDomains"),
                .key("example.com"),
                .key("NSIncludesSubdomains")
            ]
        )
    }
}

final class InformationValueManagerTests: XCTestCase {
    private let dictionary: [String: Any] = [
        "CFBundleIdentifier": "dev.iroiro.Sample",
        "CFBundleVersion": "3",
        "NSAppTransportSecurity": [
            "NSAllowsArbitraryLoads": true,
            "NSExceptionDomains": [
                "example.com": [
                    "NSIncludesSubdomains": true
                ]
            ]
        ],
        "CFBundleURLTypes": [
            [
                "CFBundleURLName": "dev.iroiro.Sample",
                "CFBundleURLSchemes": ["sample", "sample-beta"]
            ]
        ],
        "LSEnvironment": [
            "FOO": "BAR"
        ]
    ]

    func testTopLevelValue() {
        let value: String? = InformationValueManager.shared.getValueIfPresent(
            key: .bundleIdentifier,
            in: dictionary
        )
        XCTAssertEqual(value, "dev.iroiro.Sample")
    }

    func testStandaloneKeyReturnsNestedConcreteDictionary() {
        let value: [String: [String: Bool]]? = InformationValueManager.shared.getValueIfPresent(
            key: .appTransportSecurity.exceptionDomains,
            in: dictionary
        )
        XCTAssertEqual(value, ["example.com": ["NSIncludesSubdomains": true]])
    }

    func testNestedDictionaryValue() {
        let value: Bool? = InformationValueManager.shared.getValueIfPresent(
            key: .appTransportSecurity.allowsArbitraryLoads,
            in: dictionary
        )
        XCTAssertEqual(value, true)
    }

    func testDeeplyNestedValue() {
        let value: Bool? = InformationValueManager.shared.getValueIfPresent(
            key: .appTransportSecurity.exceptionDomains["example.com"].includesSubdomains,
            in: dictionary
        )
        XCTAssertEqual(value, true)
    }

    func testNestedArrayValue() {
        let schemes: [String]? = InformationValueManager.shared.getValueIfPresent(
            key: .urlTypes[0].urlSchemes,
            in: dictionary
        )
        XCTAssertEqual(schemes, ["sample", "sample-beta"])

        let scheme: String? = InformationValueManager.shared.getValueIfPresent(
            key: .urlTypes[0].urlSchemes.appending(index: 1),
            in: dictionary
        )
        XCTAssertEqual(scheme, "sample-beta")
    }

    func testLiteralNestedKeyLookup() {
        let value: Bool? = InformationValueManager.shared.getValueIfPresent(
            key: "NSAppTransportSecurity.NSAllowsArbitraryLoads",
            in: dictionary
        )
        XCTAssertEqual(value, true)

        let schemes: [String]? = InformationValueManager.shared.getValueIfPresent(
            key: "CFBundleURLTypes[0].CFBundleURLSchemes",
            in: dictionary
        )
        XCTAssertEqual(schemes, ["sample", "sample-beta"])

        let includesSubdomains: Bool? = InformationValueManager.shared.getValueIfPresent(
            key: "NSAppTransportSecurity.NSExceptionDomains[example.com].NSIncludesSubdomains",
            in: dictionary
        )
        XCTAssertEqual(includesSubdomains, true)
    }

    func testConcreteTypedDictionary() {
        let value: [String: String]? = InformationValueManager.shared.getValueIfPresent(
            key: .environment,
            in: dictionary
        )
        XCTAssertEqual(value, ["FOO": "BAR"])
    }

    func testConcreteTypedDictionaryMismatchReturnsNil() {
        let value: [String: Bool]? = InformationValueManager.shared.getValueIfPresent(
            key: .environment,
            in: dictionary
        )
        XCTAssertNil(value)
    }

    func testMissingKeyReturnsNil() {
        let value: String? = InformationValueManager.shared.getValueIfPresent(
            key: .displayName,
            in: dictionary
        )
        XCTAssertNil(value)
    }

    func testOutOfBoundsIndexReturnsNil() {
        let value: String? = InformationValueManager.shared.getValueIfPresent(
            key: .urlTypes[5].urlName,
            in: dictionary
        )
        XCTAssertNil(value)
    }

    func testTypeMismatchReturnsNil() {
        let value: Int? = InformationValueManager.shared.getValueIfPresent(
            key: .bundleIdentifier,
            in: dictionary
        )
        XCTAssertNil(value)
    }
}
