// The Swift Programming Language
// https://docs.swift.org/swift-book

//import InformationStringKey

@attached(accessor, names: named(get))
public macro Information(_ key: InformationStringKey) =
  #externalMacro(module: "InformationMacros", type: "InformationMacro")
