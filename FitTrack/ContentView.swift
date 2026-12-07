//
//  ContentView.Swift
//  FitTrack
//
//  Created by Zebulun on 12/3/26.
//


import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.07, green: 0.09, blue: 0.11)
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    Text("FIT TRACK")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)

                    Text("Your fitness journey starts here.")
                        .foregroundColor(.gray)

                    NavigationLink(destination: WorkoutView()) {                        menuButton("Start Workout")
                    }

                    NavigationLink(destination: HistoryView()) {                        menuButton("Workout History")
                    }

                    NavigationLink(destination: ProgressView()) {                    menuButton("My Progress")
                    }
                }
                .padding(30)
            }
        }
        .preferredColorScheme(.dark)
    }

    func menuButton(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 18, weight: .bold))
            .foregroundColor(.black)
            .frame(maxWidth: .infinity)
            .frame(height: 55)
            .background(Color.green)
            .cornerRadius(14)
    }
}

struct WorkoutView: View {

    let workouts = [
        "Chest", "Back", "Legs",
        "Shoulders", "Arms", "Abs"
    ]

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.09, blue: 0.11)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Text("Choose Your Workout")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                ForEach(workouts, id: \.self) { workout in
                    NavigationLink(destination: ExerciseView(muscleGroup: workout)) {                        Text(workout)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(Color.green)
                            .cornerRadius(14)
                    }
                }
            }
            .padding(30)
        }
    }
}

struct ExerciseView: View {

    let muscleGroup: String

    let exercises: [String: [String]] = [
        "Chest": ["Bench Press", "Incline Press", "Chest Fly"],
        "Back": ["Lat Pulldown", "Barbell Row", "Pull Ups"],
        "Legs": ["Squats", "Leg Press", "Leg Curl"],
        "Shoulders": ["Shoulder Press", "Lateral Raise", "Rear Delt Fly"],
        "Arms": ["Bicep Curl", "Tricep Pushdown", "Hammer Curl"],
        "Abs": ["Crunches", "Leg Raises", "Cable Crunch"]
    ]

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.09, blue: 0.11)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("\(muscleGroup) Workout")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                ForEach(exercises[muscleGroup] ?? [], id: \.self) { exercise in
                    NavigationLink(destination: LogExerciseView(muscleGroup: muscleGroup, exercise: exercise)) {                        Text(exercise)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(Color.green)
                            .cornerRadius(14)
                    }
                }
            }
            .padding(30)
        }
    }
}

struct LogExerciseView: View {

    let muscleGroup: String
    let exercise: String

    @State private var weight = ""
    @State private var sets = ""
    @State private var reps = ""
    @State private var showAlert = false

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.09, blue: 0.11)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text(exercise)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                TextField("Weight (lbs)", text: $weight)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)

                TextField("Number of Sets", text: $sets)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)

                TextField("Reps per Set", text: $reps)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)

                Button("Save Exercise") {
                    saveExercise()
                }
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 55)
                .background(Color.green)
                .cornerRadius(14)
                .disabled(!validInput)
                .opacity(validInput ? 1 : 0.5)
            }
            .padding(30)
        }
        .alert("Exercise Saved!", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        }
    }

    var validInput: Bool {
        guard let w = Double(weight),
              let s = Int(sets),
              let r = Int(reps) else {
            return false
        }
        return w.isFinite && w >= 0 && s > 0 && r > 0
    }

    func saveExercise() {
        guard validInput else { return }

        var records = UserDefaults.standard.array(
            forKey: "savedExercises"
        ) as? [[String: Any]] ?? []

        let record: [String: Any] = [
            "muscleGroup": muscleGroup,
            "exercise": exercise,
            "weight": Double(weight) ?? 0,
            "sets": Int(sets) ?? 0,
            "reps": Int(reps) ?? 0,
            "date": Date().timeIntervalSince1970
        ]

        records.append(record)

        UserDefaults.standard.set(
            records, forKey: "savedExercises"
        )

        showAlert = true
        weight = ""
        sets = ""
        reps = ""
    }
}

struct HistoryView: View {

    @State private var records: [[String: Any]] = []

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.09, blue: 0.11)
                .ignoresSafeArea()

            VStack {
                Text("Workout History")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding()

                if records.isEmpty {
                    Text("No workouts saved yet.")
                        .foregroundColor(.gray)

                    Spacer()
                } else {
                    List {
                        ForEach(records.indices, id: \.self) { index in
                            let record = records[index]

                            VStack(alignment: .leading, spacing: 8) {
                                Text(record["exercise"] as? String ?? "")
                                    .font(.headline)
                                    .foregroundColor(.green)

                                Text(record["muscleGroup"] as? String ?? "")
                                    .foregroundColor(.gray)

                                Text("Weight: \(record["weight"] as? Double ?? 0, specifier: "%.1f") lbs")

                                Text("Sets: \(record["sets"] as? Int ?? 0) | Reps: \(record["reps"] as? Int ?? 0)")

                                Text(Date(timeIntervalSince1970:
                                    record["date"] as? Double ?? 0),
                                    style: .date)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding(.vertical, 8)
                            .listRowBackground(Color.white.opacity(0.08))
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .onAppear {
            let saved = UserDefaults.standard.array(
                forKey: "savedExercises"
            ) as? [[String: Any]] ?? []

            records = Array(saved.reversed())
        }
    }
}

struct ProgressView: View {

    @State private var records: [[String: Any]] = []

    var totalSets: Int {
        records.reduce(0) {
            $0 + ($1["sets"] as? Int ?? 0)
        }
    }

    var totalReps: Int {
        records.reduce(0) {
            $0 + ($1["sets"] as? Int ?? 0)
                * ($1["reps"] as? Int ?? 0)
        }
    }

    var totalVolume: Double {
        records.reduce(0.0) {
            $0 + ($1["weight"] as? Double ?? 0)
                * Double($1["sets"] as? Int ?? 0)
                * Double($1["reps"] as? Int ?? 0)
        }
    }

    var trainingDays: Int {
        let dates = records.compactMap { record -> Date? in
            guard let timestamp = record["date"] as? Double else {
                return nil
            }

            return Calendar.current.startOfDay(
                for: Date(timeIntervalSince1970: timestamp)
            )
        }

        return Set(dates).count
    }

    var mostLoggedGroup: String {
        let groups = records.compactMap {
            $0["muscleGroup"] as? String
        }

        let counts = Dictionary(grouping: groups, by: { $0 })

        return counts.max {
            $0.value.count < $1.value.count
        }?.key ?? "None"
    }

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.09, blue: 0.11)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {

                    Text("My Progress")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)

                    statCard("Exercises Logged", "\(records.count)")
                    statCard("Total Sets", "\(totalSets)")
                    statCard("Total Reps", "\(totalReps)")
                    statCard("Training Days", "\(trainingDays)")
                    statCard("Total Lifted Volume",
                             "\(totalVolume.formatted()) lbs")
                    statCard("Most Logged Muscle Group",
                             mostLoggedGroup)

                    Text("Volume = weight × sets × reps")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(24)
            }
        }
        .onAppear {
            records = UserDefaults.standard.array(
                forKey: "savedExercises"
            ) as? [[String: Any]] ?? []
        }
    }

    func statCard(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 15))
                .foregroundColor(.gray)

            Text(value)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.green)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.white.opacity(0.08))
        .cornerRadius(14)
    }
}
