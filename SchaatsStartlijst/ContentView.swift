import SwiftUI

struct ContentView: View {
    @StateObject private var store = StartListStore()
    @State private var showPDFPicker = false
    @State private var showSelection = false
    @State private var showAbout = false

    var body: some View {
        NavigationStack {
            Group {
                if store.startList == nil {
                    EmptyStateView {
                        showPDFPicker = true
                    }
                } else {
                    RaceView(store: store, onEditSelection: { showSelection = true })
                }
            }
            .navigationTitle("Startlijst")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if store.startList != nil {
                        Button {
                            showSelection = true
                        } label: {
                            Label("Selectie", systemImage: "checklist")
                        }
                    }
                    Button {
                        showPDFPicker = true
                    } label: {
                        Label("PDF openen", systemImage: "doc.badge.plus")
                    }
                }
            }
            .sheet(isPresented: $showPDFPicker) {
                PDFPicker { url in
                    showPDFPicker = false
                    store.load(url: url)
                }
            }
            .sheet(isPresented: $showSelection) {
                if store.startList != nil {
                    SelectionView(store: store)
                }
            }
            .alert("Kan PDF niet laden", isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } }
            )) {
                Button("OK") { store.errorMessage = nil }
            } message: {
                Text(store.errorMessage ?? "Onbekende fout")
            }
        }
    }
}

private struct EmptyStateView: View {
    let openPDF: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "figure.skating")
                .font(.system(size: 60))
                .symbolRenderingMode(.hierarchical)
            Text("Startlijst openen")
                .font(.title2.bold())
            Text("Laad een PDF-startlijst. Daarna kun je schaatsers aanvinken en tijdens de wedstrijd alleen jouw selectie of een club bekijken.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 28)
            Button("Kies PDF") {
                openPDF()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
