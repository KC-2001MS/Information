//
//  InformationStringKey.swift
//  Information
//
//  Created by Keisuke Chinone on 8/14/24.
//

// MARK: - Key scopes
//
// Phantom types that identify where a key sits in the Info.plist hierarchy.
// Child keys are declared in extensions constrained to their parent's scope,
// so a nesting that does not exist in the Info.plist does not compile:
// `.appTransportSecurity.allowsArbitraryLoads` is valid,
// `.copyright.allowsArbitraryLoads` is a compile error.

/// The scope of a terminal value with no predefined child keys.
public enum ValueScope {}
/// The scope of keys created from string literals; nesting is unrestricted.
public enum CustomScope {}
/// The scope of `NSAppTransportSecurity`.
public enum AppTransportSecurityScope {}
/// The scope of `NSExceptionDomains`.
public enum ExceptionDomainsScope {}
/// The scope of a domain dictionary in `NSExceptionDomains`.
public enum ExceptionDomainScope {}
/// The scope of `CFBundleURLTypes`.
public enum URLTypesScope {}
/// The scope of an element of `CFBundleURLTypes`.
public enum URLTypeScope {}
/// The scope of `CFBundleDocumentTypes`.
public enum DocumentTypesScope {}
/// The scope of an element of `CFBundleDocumentTypes`.
public enum DocumentTypeScope {}
/// The scope of `CFBundleIcons`.
public enum IconsScope {}
/// The scope of `CFBundlePrimaryIcon`.
public enum PrimaryIconScope {}
/// The scope of `UIApplicationSceneManifest`.
public enum SceneManifestScope {}
/// The scope of `UILaunchScreen`.
public enum LaunchScreenScope {}

/// A single element of a key path into the Info.plist.
@frozen
public enum InformationKeyComponent: Equatable, Sendable {
    /// A key in a dictionary value.
    case key(String)
    /// An index in an array value.
    case index(Int)
}

// MARK: - Key type

/// A key that identifies a value in a bundle's Info.plist.
///
/// A key is made up of one or more components, which allows it to refer to
/// values nested inside dictionaries and arrays. Child keys are chained with
/// dot syntax, and array elements or domain names with subscripts:
/// ```swift
/// .appTransportSecurity                      // the whole dictionary
/// .appTransportSecurity.allowsArbitraryLoads // a nested value
/// .urlTypes[0].urlSchemes                    // inside an array element
/// ```
/// The `Scope` parameter tracks the key's position in the hierarchy, so only
/// child keys that actually exist under the parent are available.
///
/// Keys written as string literals are undefined keys, so they nest freely:
/// the literal is a key path where dictionary keys are joined with `.`, array
/// indices are written as `[n]`, and a key that itself contains dots is
/// written in brackets:
/// ```swift
/// "NSAppTransportSecurity.NSAllowsArbitraryLoads"
/// "CFBundleURLTypes[0].CFBundleURLSchemes"
/// "NSAppTransportSecurity.NSExceptionDomains[example.com]"
/// ```
@frozen
public struct InformationStringKey<Scope>: Equatable, Sendable {
    public typealias Component = InformationKeyComponent

    /// The components that make up this key, from the top-level key down to the target value.
    public var components: [InformationKeyComponent]

    /// A string representation of the key. Nested components are joined with ".".
    public var key: String {
        components.map { component in
            switch component {
            case .key(let key):
                return key
            case .index(let index):
                return String(index)
            }
        }.joined(separator: ".")
    }

    public init(_ value: String) {
        self.components = [.key(value)]
    }

    public init(components: [InformationKeyComponent]) {
        self.components = components
    }
}

extension InformationStringKey {
    fileprivate func child<ChildScope>(_ key: String) -> InformationStringKey<ChildScope> {
        InformationStringKey<ChildScope>(components: components + [.key(key)])
    }

    fileprivate func element<ChildScope>(_ index: Int) -> InformationStringKey<ChildScope> {
        InformationStringKey<ChildScope>(components: components + [.index(index)])
    }
}

public extension InformationStringKey {
    /// Returns a key that refers to `child` inside the dictionary value of this key.
    /// An escape hatch for keys this library does not predefine.
    func appending(_ child: String) -> InformationStringKey<CustomScope> {
        InformationStringKey<CustomScope>(components: components + [.key(child)])
    }

    /// Returns a key that refers to the element at `index` inside the array value of this key.
    /// An escape hatch for keys this library does not predefine.
    func appending(index: Int) -> InformationStringKey<CustomScope> {
        InformationStringKey<CustomScope>(components: components + [.index(index)])
    }
}

// String literals describe undefined keys, so nesting is unrestricted: the
// literal is parsed as a key path — dictionary keys joined with ".", array
// indices written as "[n]", and bracketed text that is not an integer is a
// single key taken as-is (for keys containing dots, such as domain names):
// "NSAppTransportSecurity.NSExceptionDomains[example.com]".
extension InformationStringKey: ExpressibleByUnicodeScalarLiteral,
                                ExpressibleByExtendedGraphemeClusterLiteral,
                                ExpressibleByStringLiteral,
                                ExpressibleByStringInterpolation where Scope == CustomScope {
    public init(unicodeScalarLiteral value: UnicodeScalar) {
        self.init(keyPathLiteral: String(value))
    }

    public init(extendedGraphemeClusterLiteral value: String) {
        self.init(keyPathLiteral: value)
    }

    public init(stringLiteral value: String) {
        self.init(keyPathLiteral: value)
    }
}

extension InformationStringKey where Scope == CustomScope {
    fileprivate init(keyPathLiteral value: String) {
        self.init(components: InformationKeyComponent.parse(keyPath: value))
    }
}

public extension InformationKeyComponent {
    /// Parses a key-path literal: dictionary keys joined with ".", array
    /// indices written as "[n]", and bracketed non-integer text taken as-is.
    static func parse(keyPath value: String) -> [InformationKeyComponent] {
        var components: [InformationKeyComponent] = []
        var currentKey = ""
        var hasPendingKey = true
        var position = value.startIndex

        while position < value.endIndex {
            let character = value[position]
            switch character {
            case ".":
                if hasPendingKey {
                    components.append(.key(currentKey))
                    currentKey = ""
                }
                hasPendingKey = true
                position = value.index(after: position)
            case "[":
                if hasPendingKey && !currentKey.isEmpty {
                    components.append(.key(currentKey))
                    currentKey = ""
                }
                hasPendingKey = false
                guard let close = value[position...].firstIndex(of: "]") else {
                    // Malformed brackets: keep the rest as part of a key
                    currentKey += value[position...]
                    hasPendingKey = true
                    position = value.endIndex
                    continue
                }
                let content = value[value.index(after: position)..<close]
                if let index = Int(content) {
                    components.append(.index(index))
                } else {
                    components.append(.key(String(content)))
                }
                position = value.index(after: close)
            default:
                currentKey.append(character)
                hasPendingKey = true
                position = value.index(after: position)
            }
        }
        if hasPendingKey {
            components.append(.key(currentKey))
        }
        return components.isEmpty ? [.key("")] : components
    }
}


// MARK: - Core bundle keys
public extension InformationStringKey {
    static var bundleType: InformationStringKey<ValueScope> { .init("CFBundlePackageType") }
    static var bundleIdentifier: InformationStringKey<ValueScope> { .init("CFBundleIdentifier") }
    static var name: InformationStringKey<ValueScope> { .init("CFBundleName") }
    static var displayName: InformationStringKey<ValueScope> { .init("CFBundleDisplayName") }
    static var spokenName: InformationStringKey<ValueScope> { .init("CFBundleSpokenName") }
    static var buildNumber: InformationStringKey<ValueScope> { .init("CFBundleVersion") }
    static var appVersion: InformationStringKey<ValueScope> { .init("CFBundleShortVersionString") }
    static var plistVersion: InformationStringKey<ValueScope> { .init("CFBundleInfoDictionaryVersion") }
    static var copyright: InformationStringKey<ValueScope> { .init("NSHumanReadableCopyright") }
    static var executableFile: InformationStringKey<ValueScope> { .init("CFBundleExecutable") }
    static var bundleSignature: InformationStringKey<ValueScope> { .init("CFBundleSignature") }
    static var iconFile: InformationStringKey<ValueScope> { .init("CFBundleIconFile") }
    static var iconName: InformationStringKey<ValueScope> { .init("CFBundleIconName") }
    static var icons: InformationStringKey<IconsScope> { .init("CFBundleIcons") }
    static var principalClass: InformationStringKey<ValueScope> { .init("NSPrincipalClass") }
    static var documentTypes: InformationStringKey<DocumentTypesScope> { .init("CFBundleDocumentTypes") }
    static var urlTypes: InformationStringKey<URLTypesScope> { .init("CFBundleURLTypes") }
    static var exportedTypeDeclarations: InformationStringKey<ValueScope> { .init("UTExportedTypeDeclarations") }
    static var importedTypeDeclarations: InformationStringKey<ValueScope> { .init("UTImportedTypeDeclarations") }
    static var usesNonExemptEncryption: InformationStringKey<ValueScope> { .init("ITSAppUsesNonExemptEncryption") }
#if os(macOS)
    static var minimumVersion: InformationStringKey<ValueScope> { .init("LSMinimumSystemVersion") }
#else
    static var minimumVersion: InformationStringKey<ValueScope> { .init("MinimumOSVersion") }
#endif
    static var defaultLanguageAndRegion: InformationStringKey<ValueScope> { .init("CFBundleDevelopmentRegion") }
    static var bundleLocalizations: InformationStringKey<ValueScope> { .init("CFBundleLocalizations") }
    static var supportsLocalizedStringsFromFrameworks: InformationStringKey<ValueScope> { .init("CFBundleAllowMixedLocalizations") }
    static var capsLockLanguageSwitchEnabled: InformationStringKey<ValueScope> { .init("TICapsLockLanguageSwitchCapable") }
    static var mainNibFileName: InformationStringKey<ValueScope> { .init("NSMainNibFile") }
    static var appTransportSecurity: InformationStringKey<AppTransportSecurityScope> { .init("NSAppTransportSecurity") }
}

// MARK: - NSAppTransportSecurity
public extension InformationStringKey where Scope == AppTransportSecurityScope {
    var allowsArbitraryLoads: InformationStringKey<ValueScope> { child("NSAllowsArbitraryLoads") }
    var allowsArbitraryLoadsInWebContent: InformationStringKey<ValueScope> { child("NSAllowsArbitraryLoadsInWebContent") }
    var allowsLocalNetworking: InformationStringKey<ValueScope> { child("NSAllowsLocalNetworking") }
    var exceptionDomains: InformationStringKey<ExceptionDomainsScope> { child("NSExceptionDomains") }
}

public extension InformationStringKey where Scope == ExceptionDomainsScope {
    /// The App Transport Security exception dictionary for `domain`.
    subscript(domain: String) -> InformationStringKey<ExceptionDomainScope> {
        child(domain)
    }
}

public extension InformationStringKey where Scope == ExceptionDomainScope {
    var includesSubdomains: InformationStringKey<ValueScope> { child("NSIncludesSubdomains") }
    var exceptionAllowsInsecureHTTPLoads: InformationStringKey<ValueScope> { child("NSExceptionAllowsInsecureHTTPLoads") }
    var exceptionRequiresForwardSecrecy: InformationStringKey<ValueScope> { child("NSExceptionRequiresForwardSecrecy") }
    var exceptionMinimumTLSVersion: InformationStringKey<ValueScope> { child("NSExceptionMinimumTLSVersion") }
}

// MARK: - CFBundleURLTypes
public extension InformationStringKey where Scope == URLTypesScope {
    /// The URL type dictionary at `index`.
    subscript(index: Int) -> InformationStringKey<URLTypeScope> {
        element(index)
    }
}

public extension InformationStringKey where Scope == URLTypeScope {
    var urlName: InformationStringKey<ValueScope> { child("CFBundleURLName") }
    var urlSchemes: InformationStringKey<ValueScope> { child("CFBundleURLSchemes") }
    var typeRole: InformationStringKey<ValueScope> { child("CFBundleTypeRole") }
}

// MARK: - CFBundleDocumentTypes
public extension InformationStringKey where Scope == DocumentTypesScope {
    /// The document type dictionary at `index`.
    subscript(index: Int) -> InformationStringKey<DocumentTypeScope> {
        element(index)
    }
}

public extension InformationStringKey where Scope == DocumentTypeScope {
    var typeName: InformationStringKey<ValueScope> { child("CFBundleTypeName") }
    var typeRole: InformationStringKey<ValueScope> { child("CFBundleTypeRole") }
    var itemContentTypes: InformationStringKey<ValueScope> { child("LSItemContentTypes") }
    var handlerRank: InformationStringKey<ValueScope> { child("LSHandlerRank") }
}

// MARK: - CFBundleIcons
public extension InformationStringKey where Scope == IconsScope {
    var primaryIcon: InformationStringKey<PrimaryIconScope> { child("CFBundlePrimaryIcon") }
}

public extension InformationStringKey where Scope == PrimaryIconScope {
    var iconFiles: InformationStringKey<ValueScope> { child("CFBundleIconFiles") }
    var iconName: InformationStringKey<ValueScope> { child("CFBundleIconName") }
}

// MARK: - Privacy usage descriptions
public extension InformationStringKey {
    static var cameraUsageDescription: InformationStringKey<ValueScope> { .init("NSCameraUsageDescription") }
    static var microphoneUsageDescription: InformationStringKey<ValueScope> { .init("NSMicrophoneUsageDescription") }
    static var photoLibraryUsageDescription: InformationStringKey<ValueScope> { .init("NSPhotoLibraryUsageDescription") }
    static var photoLibraryAddUsageDescription: InformationStringKey<ValueScope> { .init("NSPhotoLibraryAddUsageDescription") }
    static var locationWhenInUseUsageDescription: InformationStringKey<ValueScope> { .init("NSLocationWhenInUseUsageDescription") }
    static var locationAlwaysAndWhenInUseUsageDescription: InformationStringKey<ValueScope> { .init("NSLocationAlwaysAndWhenInUseUsageDescription") }
    static var locationUsageDescription: InformationStringKey<ValueScope> { .init("NSLocationUsageDescription") }
    static var contactsUsageDescription: InformationStringKey<ValueScope> { .init("NSContactsUsageDescription") }
    static var calendarsUsageDescription: InformationStringKey<ValueScope> { .init("NSCalendarsUsageDescription") }
    static var remindersUsageDescription: InformationStringKey<ValueScope> { .init("NSRemindersUsageDescription") }
    static var motionUsageDescription: InformationStringKey<ValueScope> { .init("NSMotionUsageDescription") }
    static var healthShareUsageDescription: InformationStringKey<ValueScope> { .init("NSHealthShareUsageDescription") }
    static var healthUpdateUsageDescription: InformationStringKey<ValueScope> { .init("NSHealthUpdateUsageDescription") }
    static var bluetoothAlwaysUsageDescription: InformationStringKey<ValueScope> { .init("NSBluetoothAlwaysUsageDescription") }
    static var bluetoothPeripheralUsageDescription: InformationStringKey<ValueScope> { .init("NSBluetoothPeripheralUsageDescription") }
    static var faceIDUsageDescription: InformationStringKey<ValueScope> { .init("NSFaceIDUsageDescription") }
    static var speechRecognitionUsageDescription: InformationStringKey<ValueScope> { .init("NSSpeechRecognitionUsageDescription") }
    static var siriUsageDescription: InformationStringKey<ValueScope> { .init("NSSiriUsageDescription") }
    static var appleMusicUsageDescription: InformationStringKey<ValueScope> { .init("NSAppleMusicUsageDescription") }
    static var localNetworkUsageDescription: InformationStringKey<ValueScope> { .init("NSLocalNetworkUsageDescription") }
    static var userTrackingUsageDescription: InformationStringKey<ValueScope> { .init("NSUserTrackingUsageDescription") }
    static var homeKitUsageDescription: InformationStringKey<ValueScope> { .init("NSHomeKitUsageDescription") }
    static var nfcReaderUsageDescription: InformationStringKey<ValueScope> { .init("NFCReaderUsageDescription") }
}

@available(iOS 13, macCatalyst 13, *)
public extension InformationStringKey {
    static var sceneManifest: InformationStringKey<SceneManifestScope> { .init("UIApplicationSceneManifest") }
}

@available(iOS 13, macCatalyst 13, *)
public extension InformationStringKey where Scope == SceneManifestScope {
    var supportsMultipleScenes: InformationStringKey<ValueScope> { child("UIApplicationSupportsMultipleScenes") }
    var sceneConfigurations: InformationStringKey<ValueScope> { child("UISceneConfigurations") }
}

@available(iOS 13, tvOS 13, macOS 10.15, *)
public extension InformationStringKey {
#if os(macOS)
    static var mainStoryboardFileName: InformationStringKey<ValueScope> { .init("NSMainStoryboardFile") }
#else
    static var mainStoryboardFileName: InformationStringKey<ValueScope> { .init("UIMainStoryboardFile") }
#endif
}

@available(iOS 13, tvOS 13, watchOS 6, *)
public extension InformationStringKey {
    static var launchStoryboardName: InformationStringKey<ValueScope> { .init("UILaunchStoryboardName") }
    static var requiredDeviceCapabilities: InformationStringKey<ValueScope> { .init("UIRequiredDeviceCapabilities") }
    static var backgroundModes: InformationStringKey<ValueScope> { .init("UIBackgroundModes") }
    static var appFonts: InformationStringKey<ValueScope> { .init("UIAppFonts") }
}

@available(iOS 13, *)
public extension InformationStringKey {
    static var isRequiredForiOS: InformationStringKey<ValueScope> { .init("LSRequiresIPhoneOS") }
    static var launchScreen: InformationStringKey<LaunchScreenScope> { .init("UILaunchScreen") }
    static var launchScreens: InformationStringKey<ValueScope> { .init("UILaunchScreens") }
    static var launchStoryboards: InformationStringKey<ValueScope> { .init("UILaunchStoryboards") }
    static var supportedInterfaceOrientations: InformationStringKey<ValueScope> { .init("UISupportedInterfaceOrientations") }
    static var supportedInterfaceOrientationsForiPad: InformationStringKey<ValueScope> { .init("UISupportedInterfaceOrientations~ipad") }
    static var supportedInterfaceOrientationsForiPhone: InformationStringKey<ValueScope> { .init("UISupportedInterfaceOrientations~iphone") }
    static var statusBarHidden: InformationStringKey<ValueScope> { .init("UIStatusBarHidden") }
    static var statusBarStyle: InformationStringKey<ValueScope> { .init("UIStatusBarStyle") }
    static var viewControllerBasedStatusBarAppearance: InformationStringKey<ValueScope> { .init("UIViewControllerBasedStatusBarAppearance") }
    static var requiresFullScreen: InformationStringKey<ValueScope> { .init("UIRequiresFullScreen") }
    static var userInterfaceStyle: InformationStringKey<ValueScope> { .init("UIUserInterfaceStyle") }
    static var fileSharingEnabled: InformationStringKey<ValueScope> { .init("UIFileSharingEnabled") }
    static var supportsOpeningDocumentsInPlace: InformationStringKey<ValueScope> { .init("LSSupportsOpeningDocumentsInPlace") }
    static var supportsDocumentBrowser: InformationStringKey<ValueScope> { .init("UISupportsDocumentBrowser") }
}

@available(iOS 13, *)
public extension InformationStringKey where Scope == LaunchScreenScope {
    var imageName: InformationStringKey<ValueScope> { child("UIImageName") }
    var colorName: InformationStringKey<ValueScope> { child("UIColorName") }
    var imageRespectsSafeAreaInsets: InformationStringKey<ValueScope> { child("UIImageRespectsSafeAreaInsets") }
}

@available(macOS 10.15, *)
public extension InformationStringKey {
    static var appCategory: InformationStringKey<ValueScope> { .init("LSApplicationCategoryType") }
    static var minimumVersionByArchitecture: InformationStringKey<ValueScope> { .init("LSMinimumSystemVersionByArchitecture") }
    static var helpFileName: InformationStringKey<ValueScope> { .init("CFAppleHelpAnchor") }
    static var helpBookName: InformationStringKey<ValueScope> { .init("CFBundleHelpBookName") }
    static var helpBookFolderName: InformationStringKey<ValueScope> { .init("CFBundleHelpBookFolder") }
    static var isAgentApp: InformationStringKey<ValueScope> { .init("LSUIElement") }
    static var supportsTrueScreenSizeOnMac: InformationStringKey<ValueScope> { .init("UISupportsTrueScreenSizeOnMac") }
    static var backgroundOnly: InformationStringKey<ValueScope> { .init("LSBackgroundOnly") }
    static var environment: InformationStringKey<ValueScope> { .init("LSEnvironment") }
    static var multipleInstancesProhibited: InformationStringKey<ValueScope> { .init("LSMultipleInstancesProhibited") }
    static var supportsAutomaticTermination: InformationStringKey<ValueScope> { .init("NSSupportsAutomaticTermination") }
    static var supportsSuddenTermination: InformationStringKey<ValueScope> { .init("NSSupportsSuddenTermination") }
    static var appleScriptEnabled: InformationStringKey<ValueScope> { .init("NSAppleScriptEnabled") }
}

@available(watchOS 6, *)
public extension InformationStringKey {
    static var watchOSAppIdentifier: InformationStringKey<ValueScope> { .init("WKAppBundleIdentifier") }
    static var watchOSCompanionAppIdentifier: InformationStringKey<ValueScope> { .init("WKCompanionAppBundleIdentifier") }
    static var watchOSApp: InformationStringKey<ValueScope> { .init("WKApplication") }
    static var WKWatchKitApp: InformationStringKey<ValueScope> { .init("WKWatchKitApp") }
}

@available(visionOS 1, *)
public extension InformationStringKey {
    static var preferredDefaultSceneSessionRole: InformationStringKey<ValueScope> { .init("UIApplicationPreferredDefaultSceneSessionRole") }
}
