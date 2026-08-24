//
//  InformationKeyValidator.swift
//  Information
//
//  Created by 茅根啓介 on 2026/08/24.
//

import SwiftSyntax
import SwiftDiagnostics
import SwiftSyntaxMacros
import InformationStringKey

/// Validates the key passed to `@Information` at macro-expansion time:
/// known keys must match their documented value type, and value keys must
/// not have further keys nested under them. Unknown literal keys are
/// intentionally left unchecked, since literals describe undefined keys.
enum InformationKeyValidator {
    enum KnownKey {
        /// A key holding a value of the given concrete type (written without spaces).
        case value(String)
        /// A dictionary or array key that contains nested keys.
        case container
    }

    /// Returns `true` when the key is valid; otherwise emits diagnostics and returns `false`.
    static func validate(
        keyExpression: ExprSyntax,
        declaredType: TypeSyntax,
        in context: some MacroExpansionContext
    ) -> Bool {
        let declared = normalizedTypeName(declaredType)

        if let member = keyExpression.as(MemberAccessExprSyntax.self) {
            // Chain validity is already enforced by the scope type system,
            // so only the leaf's value type needs checking here
            let leaf = member.declName.baseName.text
            if let expected = memberKeyTypes[leaf], expected != declared {
                diagnose(
                    "Key '\(leaf)' holds a value of type '\(expected)', but the property is declared as '\(declared)'",
                    id: "typeMismatch",
                    node: keyExpression,
                    in: context
                )
                return false
            }
        } else if let literal = keyExpression.as(StringLiteralExprSyntax.self),
                  let text = literal.representedLiteralValue {
            let components = InformationKeyComponent.parse(keyPath: text)
            for case .key(let key) in components.dropLast() {
                if case .value? = rawKeys[key] {
                    diagnose(
                        "'\(key)' is not a dictionary or array, so it cannot contain nested keys",
                        id: "nestedUnderValue",
                        node: keyExpression,
                        in: context
                    )
                    return false
                }
            }
            if case .key(let key)? = components.last,
               case .value(let expected)? = rawKeys[key],
               expected != declared {
                diagnose(
                    "Key '\(key)' holds a value of type '\(expected)', but the property is declared as '\(declared)'",
                    id: "typeMismatch",
                    node: keyExpression,
                    in: context
                )
                return false
            }
        }
        return true
    }

    private static func normalizedTypeName(_ type: TypeSyntax) -> String {
        if let optional = type.as(OptionalTypeSyntax.self) {
            return normalizedTypeName(optional.wrappedType)
        }
        var name = type.trimmedDescription.filter { !$0.isWhitespace }
        if name.hasPrefix("Optional<"), name.hasSuffix(">") {
            name = String(name.dropFirst("Optional<".count).dropLast())
        }
        return name
    }

    private static func diagnose(
        _ message: String,
        id: String,
        node: some SyntaxProtocol,
        in context: some MacroExpansionContext
    ) {
        context.diagnose(
            Diagnostic(node: Syntax(node), message: ValidationMessage(message: message, id: id))
        )
    }

    private struct ValidationMessage: DiagnosticMessage {
        let message: String
        let id: String
        var diagnosticID: MessageID { MessageID(domain: "InformationMacros", id: id) }
        var severity: DiagnosticSeverity { .error }
    }

    /// Expected value types of the predefined keys, by member name.
    /// Container keys (dictionaries/arrays with nested keys) are omitted,
    /// since any concrete shape may be requested for them.
    static let memberKeyTypes: [String: String] = [
        // Core bundle keys
        "bundleType": "String",
        "bundleIdentifier": "String",
        "name": "String",
        "displayName": "String",
        "spokenName": "String",
        "buildNumber": "String",
        "appVersion": "String",
        "plistVersion": "String",
        "copyright": "String",
        "executableFile": "String",
        "bundleSignature": "String",
        "iconFile": "String",
        "iconName": "String",
        "principalClass": "String",
        "usesNonExemptEncryption": "Bool",
        "minimumVersion": "String",
        "defaultLanguageAndRegion": "String",
        "bundleLocalizations": "[String]",
        "supportsLocalizedStringsFromFrameworks": "Bool",
        "capsLockLanguageSwitchEnabled": "Bool",
        "mainNibFileName": "String",
        // NSAppTransportSecurity
        "allowsArbitraryLoads": "Bool",
        "allowsArbitraryLoadsInWebContent": "Bool",
        "allowsLocalNetworking": "Bool",
        "includesSubdomains": "Bool",
        "exceptionAllowsInsecureHTTPLoads": "Bool",
        "exceptionRequiresForwardSecrecy": "Bool",
        "exceptionMinimumTLSVersion": "String",
        // CFBundleURLTypes / CFBundleDocumentTypes elements
        "urlName": "String",
        "urlSchemes": "[String]",
        "typeRole": "String",
        "typeName": "String",
        "itemContentTypes": "[String]",
        "handlerRank": "String",
        // CFBundleIcons
        "iconFiles": "[String]",
        // Privacy usage descriptions
        "cameraUsageDescription": "String",
        "microphoneUsageDescription": "String",
        "photoLibraryUsageDescription": "String",
        "photoLibraryAddUsageDescription": "String",
        "locationWhenInUseUsageDescription": "String",
        "locationAlwaysAndWhenInUseUsageDescription": "String",
        "locationUsageDescription": "String",
        "contactsUsageDescription": "String",
        "calendarsUsageDescription": "String",
        "remindersUsageDescription": "String",
        "motionUsageDescription": "String",
        "healthShareUsageDescription": "String",
        "healthUpdateUsageDescription": "String",
        "bluetoothAlwaysUsageDescription": "String",
        "bluetoothPeripheralUsageDescription": "String",
        "faceIDUsageDescription": "String",
        "speechRecognitionUsageDescription": "String",
        "siriUsageDescription": "String",
        "appleMusicUsageDescription": "String",
        "localNetworkUsageDescription": "String",
        "userTrackingUsageDescription": "String",
        "homeKitUsageDescription": "String",
        "nfcReaderUsageDescription": "String",
        // UIApplicationSceneManifest
        "supportsMultipleScenes": "Bool",
        // UI keys
        "mainStoryboardFileName": "String",
        "launchStoryboardName": "String",
        "requiredDeviceCapabilities": "[String]",
        "backgroundModes": "[String]",
        "appFonts": "[String]",
        "isRequiredForiOS": "Bool",
        "launchStoryboards": "[String]",
        "supportedInterfaceOrientations": "[String]",
        "supportedInterfaceOrientationsForiPad": "[String]",
        "supportedInterfaceOrientationsForiPhone": "[String]",
        "statusBarHidden": "Bool",
        "statusBarStyle": "String",
        "viewControllerBasedStatusBarAppearance": "Bool",
        "requiresFullScreen": "Bool",
        "userInterfaceStyle": "String",
        "fileSharingEnabled": "Bool",
        "supportsOpeningDocumentsInPlace": "Bool",
        "supportsDocumentBrowser": "Bool",
        // UILaunchScreen
        "imageName": "String",
        "colorName": "String",
        "imageRespectsSafeAreaInsets": "Bool",
        // macOS
        "appCategory": "String",
        "minimumVersionByArchitecture": "[String:String]",
        "helpFileName": "String",
        "helpBookName": "String",
        "helpBookFolderName": "String",
        "isAgentApp": "Bool",
        "supportsTrueScreenSizeOnMac": "Bool",
        "backgroundOnly": "Bool",
        "environment": "[String:String]",
        "multipleInstancesProhibited": "Bool",
        "supportsAutomaticTermination": "Bool",
        "supportsSuddenTermination": "Bool",
        "appleScriptEnabled": "Bool",
        // watchOS
        "watchOSAppIdentifier": "String",
        "watchOSCompanionAppIdentifier": "String",
        "watchOSApp": "Bool",
        "WKWatchKitApp": "Bool",
        // visionOS
        "preferredDefaultSceneSessionRole": "String",
    ]

    /// Known raw Info.plist keys used in string-literal key paths.
    /// Unknown keys are intentionally unchecked.
    static let rawKeys: [String: KnownKey] = [
        // Containers
        "NSAppTransportSecurity": .container,
        "NSExceptionDomains": .container,
        "UIApplicationSceneManifest": .container,
        "UISceneConfigurations": .container,
        "UILaunchScreen": .container,
        "UILaunchScreens": .container,
        "CFBundleIcons": .container,
        "CFBundlePrimaryIcon": .container,
        "CFBundleURLTypes": .container,
        "CFBundleDocumentTypes": .container,
        "UTExportedTypeDeclarations": .container,
        "UTImportedTypeDeclarations": .container,
        // Strings
        "CFBundlePackageType": .value("String"),
        "CFBundleIdentifier": .value("String"),
        "CFBundleName": .value("String"),
        "CFBundleDisplayName": .value("String"),
        "CFBundleSpokenName": .value("String"),
        "CFBundleVersion": .value("String"),
        "CFBundleShortVersionString": .value("String"),
        "CFBundleInfoDictionaryVersion": .value("String"),
        "NSHumanReadableCopyright": .value("String"),
        "CFBundleExecutable": .value("String"),
        "CFBundleSignature": .value("String"),
        "CFBundleIconFile": .value("String"),
        "CFBundleIconName": .value("String"),
        "NSPrincipalClass": .value("String"),
        "LSMinimumSystemVersion": .value("String"),
        "MinimumOSVersion": .value("String"),
        "CFBundleDevelopmentRegion": .value("String"),
        "NSMainNibFile": .value("String"),
        "NSMainStoryboardFile": .value("String"),
        "UIMainStoryboardFile": .value("String"),
        "UILaunchStoryboardName": .value("String"),
        "LSApplicationCategoryType": .value("String"),
        "CFAppleHelpAnchor": .value("String"),
        "CFBundleHelpBookName": .value("String"),
        "CFBundleHelpBookFolder": .value("String"),
        "UIStatusBarStyle": .value("String"),
        "UIUserInterfaceStyle": .value("String"),
        "WKAppBundleIdentifier": .value("String"),
        "WKCompanionAppBundleIdentifier": .value("String"),
        "UIApplicationPreferredDefaultSceneSessionRole": .value("String"),
        "CFBundleURLName": .value("String"),
        "CFBundleTypeRole": .value("String"),
        "CFBundleTypeName": .value("String"),
        "LSHandlerRank": .value("String"),
        "NSExceptionMinimumTLSVersion": .value("String"),
        "UIImageName": .value("String"),
        "UIColorName": .value("String"),
        "NSCameraUsageDescription": .value("String"),
        "NSMicrophoneUsageDescription": .value("String"),
        "NSPhotoLibraryUsageDescription": .value("String"),
        "NSPhotoLibraryAddUsageDescription": .value("String"),
        "NSLocationWhenInUseUsageDescription": .value("String"),
        "NSLocationAlwaysAndWhenInUseUsageDescription": .value("String"),
        "NSLocationUsageDescription": .value("String"),
        "NSContactsUsageDescription": .value("String"),
        "NSCalendarsUsageDescription": .value("String"),
        "NSRemindersUsageDescription": .value("String"),
        "NSMotionUsageDescription": .value("String"),
        "NSHealthShareUsageDescription": .value("String"),
        "NSHealthUpdateUsageDescription": .value("String"),
        "NSBluetoothAlwaysUsageDescription": .value("String"),
        "NSBluetoothPeripheralUsageDescription": .value("String"),
        "NSFaceIDUsageDescription": .value("String"),
        "NSSpeechRecognitionUsageDescription": .value("String"),
        "NSSiriUsageDescription": .value("String"),
        "NSAppleMusicUsageDescription": .value("String"),
        "NSLocalNetworkUsageDescription": .value("String"),
        "NSUserTrackingUsageDescription": .value("String"),
        "NSHomeKitUsageDescription": .value("String"),
        "NFCReaderUsageDescription": .value("String"),
        // Booleans
        "ITSAppUsesNonExemptEncryption": .value("Bool"),
        "CFBundleAllowMixedLocalizations": .value("Bool"),
        "TICapsLockLanguageSwitchCapable": .value("Bool"),
        "LSRequiresIPhoneOS": .value("Bool"),
        "UIStatusBarHidden": .value("Bool"),
        "UIViewControllerBasedStatusBarAppearance": .value("Bool"),
        "UIRequiresFullScreen": .value("Bool"),
        "UIFileSharingEnabled": .value("Bool"),
        "LSSupportsOpeningDocumentsInPlace": .value("Bool"),
        "UISupportsDocumentBrowser": .value("Bool"),
        "LSUIElement": .value("Bool"),
        "UISupportsTrueScreenSizeOnMac": .value("Bool"),
        "LSBackgroundOnly": .value("Bool"),
        "LSMultipleInstancesProhibited": .value("Bool"),
        "NSSupportsAutomaticTermination": .value("Bool"),
        "NSSupportsSuddenTermination": .value("Bool"),
        "NSAppleScriptEnabled": .value("Bool"),
        "WKApplication": .value("Bool"),
        "WKWatchKitApp": .value("Bool"),
        "NSAllowsArbitraryLoads": .value("Bool"),
        "NSAllowsArbitraryLoadsInWebContent": .value("Bool"),
        "NSAllowsLocalNetworking": .value("Bool"),
        "NSIncludesSubdomains": .value("Bool"),
        "NSExceptionAllowsInsecureHTTPLoads": .value("Bool"),
        "NSExceptionRequiresForwardSecrecy": .value("Bool"),
        "UIApplicationSupportsMultipleScenes": .value("Bool"),
        "UIImageRespectsSafeAreaInsets": .value("Bool"),
        "UIApplicationSupportsIndirectInputEvents": .value("Bool"),
        // String arrays
        "CFBundleLocalizations": .value("[String]"),
        "UIBackgroundModes": .value("[String]"),
        "UIAppFonts": .value("[String]"),
        "UIRequiredDeviceCapabilities": .value("[String]"),
        "UISupportedInterfaceOrientations": .value("[String]"),
        "UISupportedInterfaceOrientations~ipad": .value("[String]"),
        "UISupportedInterfaceOrientations~iphone": .value("[String]"),
        "UILaunchStoryboards": .value("[String]"),
        "CFBundleURLSchemes": .value("[String]"),
        "LSItemContentTypes": .value("[String]"),
        "CFBundleIconFiles": .value("[String]"),
        "CFBundleSupportedPlatforms": .value("[String]"),
        // String dictionaries
        "LSEnvironment": .value("[String:String]"),
        "LSMinimumSystemVersionByArchitecture": .value("[String:String]"),
    ]
}
