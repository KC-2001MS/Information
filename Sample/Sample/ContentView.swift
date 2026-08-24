//
//  ContentView.swift
//  Sample
//
//  Created by Keisuke Chinone on 8/15/24.
//


import SwiftUI
import Information

struct ContentView: View {
    // Keys that always exist in the built app are declared non-optional
    @Information(.name) var name: String
    @Information(.bundleIdentifier) var bundleIdentifier: String
    @Information(.executableFile) var executableFile: String
    @Information(.bundleType) var bundleType: String
    @Information(.appVersion) var appVersion: String
    @Information(.buildNumber) var buildNumber: String
    @Information(.plistVersion) var plistVersion: String
    @Information(.defaultLanguageAndRegion) var defaultLanguageAndRegion: String
    @Information(.minimumVersion) var minimumVersion: String
    @Information(.copyright) var copyright: String

    @Information(.statusBarStyle) var statusBarStyle: String?
    @Information(.supportedInterfaceOrientationsForiPad) var iPadOrientations: [String]?
    @Information(.supportedInterfaceOrientationsForiPhone) var iPhoneOrientations: [String]?

    // Keys this library does not predefine are written as string literals
    @Information("Test") var test: String
    @Information("CFBundleSupportedPlatforms") var supportedPlatforms: [String]
    @Information("UIApplicationSupportsIndirectInputEvents") var supportsIndirectInputEvents: Bool
    @Information("DTXcode") var xcodeVersion: String?
    @Information("DTPlatformVersion") var platformVersion: String?
    // Literal keys nest freely: dictionary keys joined with ".", array indices as "[n]"
    @Information("NSAppTransportSecurity.NSAllowsLocalNetworking") var literalLocalNetworking: Bool
    @Information("CFBundleURLTypes[0].CFBundleURLSchemes") var literalURLSchemes: [String]

    // Nested keys whose values exist in the Info.plist
    @Information(.appTransportSecurity.allowsArbitraryLoads) var allowsArbitraryLoads: Bool
    @Information(.appTransportSecurity.allowsLocalNetworking) var allowsLocalNetworking: Bool
    @Information(.appTransportSecurity.exceptionDomains) var exceptionDomains: [String: [String: Bool]]
    @Information(.appTransportSecurity.exceptionDomains["example.com"].includesSubdomains) var includesSubdomains: Bool
    @Information(.urlTypes[0].urlName) var urlTypeName: String
    @Information(.urlTypes[0].urlSchemes) var urlSchemes: [String]
    @Information(.urlTypes[0].typeRole) var urlTypeRole: String

    // Keys missing from the Info.plist return nil when declared optional
    @Information(.displayName) var displayName: String?
    @Information(.spokenName) var spokenName: String?
    @Information(.appTransportSecurity.exceptionDomains["missing.example"].includesSubdomains) var missingDomain: Bool?
    @Information(.urlTypes[1].urlName) var secondURLTypeName: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Bundle") {
                    LabeledContent("Name", value: name)
                    LabeledContent("Identifier", value: bundleIdentifier)
                    LabeledContent("Executable", value: executableFile)
                    LabeledContent("Package Type", value: bundleType)
                    LabeledContent("Version", value: appVersion)
                    LabeledContent("Build", value: buildNumber)
                    LabeledContent("Info.plist Version", value: plistVersion)
                    LabeledContent("Development Region", value: defaultLanguageAndRegion)
                    LabeledContent("Minimum OS Version", value: minimumVersion)
                    LabeledContent("Copyright", value: copyright)
                }
                Section("UI") {
                    LabeledContent("Status Bar Style", value: describe(statusBarStyle))
                    LabeledContent("iPad Orientations", value: describe(iPadOrientations))
                    LabeledContent("iPhone Orientations", value: describe(iPhoneOrientations))
                }
                Section("Custom Keys") {
                    LabeledContent("Test", value: test)
                    LabeledContent("Supported Platforms", value: supportedPlatforms.joined(separator: ", "))
                    LabeledContent("Indirect Input Events", value: String(describing: supportsIndirectInputEvents))
                    LabeledContent("Xcode", value: describe(xcodeVersion))
                    LabeledContent("Platform Version", value: describe(platformVersion))
                    LabeledContent("Literal: ATS Local Networking", value: String(describing: literalLocalNetworking))
                    LabeledContent("Literal: URL Schemes", value: literalURLSchemes.joined(separator: ", "))
                }
                Section("Nested Keys") {
                    LabeledContent("ATS Arbitrary Loads", value: String(describing: allowsArbitraryLoads))
                    LabeledContent("ATS Local Networking", value: String(describing: allowsLocalNetworking))
                    LabeledContent("ATS Exception Domains", value: String(describing: exceptionDomains))
                    LabeledContent("example.com Includes Subdomains", value: String(describing: includesSubdomains))
                    LabeledContent("URL Type Name", value: urlTypeName)
                    LabeledContent("URL Schemes", value: urlSchemes.joined(separator: ", "))
                    LabeledContent("URL Type Role", value: urlTypeRole)
                }
                Section("Missing Keys (nil)") {
                    LabeledContent("Display Name", value: describe(displayName))
                    LabeledContent("Spoken Name", value: describe(spokenName))
                    LabeledContent("missing.example Includes Subdomains", value: describe(missingDomain))
                    LabeledContent("Second URL Type Name", value: describe(secondURLTypeName))
                }
            }
            .formStyle(.grouped)
        }
    }

    private func describe(_ value: (some Any)?) -> String {
        value.map { String(describing: $0) } ?? "nil"
    }

    private func describe(_ value: [String]?) -> String {
        value?.joined(separator: ", ") ?? "nil"
    }
}

#Preview {
    ContentView()
}
