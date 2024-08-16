//
//  ContentView.swift
//  Sample
//  
//  Created by Keisuke Chinone on 8/15/24.
//


import SwiftUI
import Information

struct ContentView: View {
    
    @Information(.copyright) var copyright: String
    
    var body: some View {
        NavigationStack {
            Form {
                Text("\(copyright)")
            }
            .formStyle(.grouped)
        }
    }
}

#Preview {
    ContentView()
}
