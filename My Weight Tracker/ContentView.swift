import SwiftUI
import Charts

struct WeightEntry: Codable {
    var weight: Double
    var date: Date
}

struct ContentView: View {
    
    @State private var weight = ""
    @State private var date = Date()
    @State private var entries: [WeightEntry] = []
    @State private var message = ""
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text("My Weight Tracker")
                .font(.largeTitle)
                .bold()
            
            TextField("Enter weight in lbs", text: $weight)
                .textFieldStyle(.roundedBorder)
            
            DatePicker("Date and Time", selection: $date)
            
            Button("Save Weight") {
                saveWeight()
            }
            .buttonStyle(.borderedProminent)
            
            Text(message)
            
            Text("Saved Entries: \(entries.count)")

            Text("Weight History")
                .font(.title2)
                .bold()

            Chart {
                ForEach(entries.indices, id: \.self) { index in

                    LineMark(
                        x: .value("Date", entries[index].date),
                        y: .value("Weight", entries[index].weight)
                    )

                    PointMark(
                        x: .value("Date", entries[index].date),
                        y: .value("Weight", entries[index].weight)
                    )
                }
            }
            .frame(height: 250)

            Spacer()
        }
        .padding()
        .onAppear {
            loadWeights()
        }
    }
    
    func saveWeight() {
        if let number = Double(weight), number > 0,
           number.isFinite {
            
            let entry = WeightEntry(weight: number, date: date)
            entries.append(entry)
            entries.sort { $0.date < $1.date }
            
            if let data = try? JSONEncoder().encode(entries) {
                UserDefaults.standard.set(data, forKey: "weights")
                message = "Weight saved successfully!"
                weight = ""
            }
            
        } else {
            message = "Please enter a valid weight."
        }
    }
    
    func loadWeights() {
        if let data = UserDefaults.standard.data(forKey: "weights") {
            if let saved = try? JSONDecoder().decode(
                [WeightEntry].self, from: data) {
                entries = saved
            }
        }
    }
}

#Preview {
    ContentView()
}
