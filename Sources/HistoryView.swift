import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.convs) { c in
                    Button {
                        store.currentID = c.id
                        store.tab = 0
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(c.title).foregroundColor(Theme.text)
                            Text(c.updated, style: .date).font(.caption).foregroundColor(Theme.sub)
                        }
                    }
                    .listRowBackground(Theme.card)
                }
                .onDelete { idx in
                    for i in idx { store.delete(store.convs[i].id) }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("历史对话")
            .navigationBarTitleDisplayMode(.inline)
            .overlay { if store.convs.isEmpty { Text("还没有对话").foregroundColor(Theme.sub) } }
        }
    }
}
