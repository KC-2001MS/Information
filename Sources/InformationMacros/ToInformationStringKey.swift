//
//  InformationStringKey.swift
//  Information
//
//  Created by 茅根啓介 on 2024/12/25.
//
import InformationStringKey

@freestanding(expression)
macro ToInformationStringKey(_ value: String) -> InformationStringKey<CustomScope> =
  #externalMacro(module: "ToInformationStringKeyMacros", type: "ToInformationStringKeyMacro")
