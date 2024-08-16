//
//  InformationStringKey.swift
//  Information
//  
//  Created by Keisuke Chinone on 8/14/24.
//

@frozen
public struct InformationStringKey: Equatable {
    public var key: String
    
    public init(_ value: String) {
        self.key = value
    }
}

extension InformationStringKey: ExpressibleByExtendedGraphemeClusterLiteral {
    public init(extendedGraphemeClusterLiteral value: String) {
        self.key = value
    }
}

extension InformationStringKey: ExpressibleByStringInterpolation, ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self = .init(value)
    }
}

extension InformationStringKey: ExpressibleByUnicodeScalarLiteral {
    public init(unicodeScalarLiteral value: UnicodeScalar) {
        self.key = String(value)
    }
}

public extension InformationStringKey {
    static let bundleType: Self = "CFBundleType"
    static let bundleIdentifier: Self = "CFBundleIdentifier"
    static let name: Self = "CFBundleName"
    static let displayName: Self = "CFBundleDisplayName"
    static let spokenName: Self = "CFBundleSpokenName"
    static let buildNumber: Self = "CFBundleVersion"
    static let appVersion: Self = "CFBundleShortVersionString"
    static let plistVersion: Self = "CFBundleInfoDictionaryVersion"
    static let copyright: Self = "NSHumanReadableCopyright"
#if os(macOS)
    static let minimumVersion: Self = "LSMinimumSystemVersion"
#else
    static let minimumVersion: Self = "MinimumOSVersion"
#endif
    static let defaultLanguageAndRegion: Self = "CFBundleDevelopmentRegion"
    static let bundleLocalizations: Self = "BundleLocalizations"
    static let supportsLocalizedStringsFromFrameworks: Self = "CFBundleAllowMixedLocalizations"
    static let capsLockLanguageSwitchEnabled: Self = "TICapsLockLanguageSwitchCapable"
    static let mainNibFileName: Self = "NSMainNibFile"
}

@available(iOS 13, macCatalyst 13, *)
public extension InformationStringKey {
    static let sceneManifest: Self = "CFBundleSceneManifest"
}

@available(iOS 13, tvOS 13, macOS 10.15, *)
public extension InformationStringKey {
#if os(macOS)
    static let mainStoryboardFileName: Self = "NSMainStoryboardFile"
#else
    static let mainStoryboardFileName: Self = "UIMainStoryboardFile"
#endif
    
}

@available(iOS 13, tvOS 13, watchOS 6, *)
public extension InformationStringKey {
    static let launchStoryboardName: Self = "UILaunchStoryboardName"
}

@available(iOS 13, *)
public extension InformationStringKey {
    static let isRequiredForiOS: Self = "LSRequiresIPhoneOS"
    static let launchScreen: Self = "UILaunchScreen"
    static let launchScreens: Self = "UILaunchScreens"
    static let launchStoryboards: Self = "UILaunchStoryboards"
}

@available(macOS 10.15, *)
public extension InformationStringKey {
    static let appCategory: Self = "CFBundleCategoryType"
    static let minimumVersionByArchitecture: Self = "LSMinimumSystemVersionByArchitecture"
    static let helpFileName: Self = "CFAppleHelpAnchor"
    static let helpBookName: Self = "CFBundleHelpBookName"
    static let helpBookFolderName: Self = "CFBundleHelpBookFolder"
    static let isAgentApp: Self = "LSUIElement"
    static let supportsTrueScreenSizeOnMac: Self = "UISupportsTrueScreenSizeOnMac"
}

@available(watchOS 6, *)
public extension InformationStringKey {
    static let watchOSAppIdentifier: Self = "WKAppBundleIdentifier"
    static let watchOSCompanionAppIdentifier: Self = "WKCompanionAppBundleIdentifier"
    static let watchOSApp: Self = "WKApplication"
    static let WKWatchKitApp: Self = "WKWatchKitApp"
}

@available(visionOS 1, *)
public extension InformationStringKey {
    static let preferredDefaultSceneSessionRole: Self = "UIApplicationPreferredDefaultSceneSessionRole"
}
