//
//  ContentView.swift
//  API Poetry Hackwich
//
//  Created by Parker Engelson on 3/5/26.
//

import SwiftUI

struct ContentView: View {
    @State private var showingAlert = false
    @State private var authors = [String]()
    var body: some View {
        NavigationView {
            List(authors, id:\.self) { author in
                NavigationLink(destination:PoemsView(author: author)) {
                   Text(author)
                }
            }
            .navigationTitle("Poetry Authors")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await getAuthors()
        }
        .alert(isPresented: $showingAlert) {
            Alert(title: Text("Loading Error"),
                  message: Text("There was a problem loading the poetry authors"),
                  dismissButton: .default(Text("OK")))
        }
    }
    
    func getAuthors() async {
        let query = "https://poetrydb.org/author"
        if let url = URL(string: query) {
            if let (data, _) = try? await URLSession.shared.data(from: url) {
                if let decodedResponse = try? JSONDecoder().decode(Authors.self, from: data) {
                    authors = decodedResponse.authors
                    return
                }
            }
        }
        showingAlert = true
    }
}
struct Authors: Codable {
    var authors: [String]
}
#Preview {
    ContentView()
}
