// The Swift Programming Language
// https://docs.swift.org/swift-book

@_exported import InformationStringKey

@attached(accessor, names: named(get))
public macro Information<Scope>(_ key: InformationStringKey<Scope>) =
  #externalMacro(module: "InformationMacros", type: "InformationMacro")
