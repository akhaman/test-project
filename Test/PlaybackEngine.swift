//
//  PlaybackEngine.swift
//  Test
//
//  Created by Akhmadeev Ruslan on 02.11.2025.
//

import Foundation
import Combine

struct Note: Equatable {
  let string: Int
  let fret: Int
  let position: Double
}

struct Measure: Equatable {
  let id: Int
  let notes: [Note]
}

final class PlaybackEngine: ObservableObject {
  @Published var currentPosition: Double = 0
  @Published var loopStart: Double = 0.2
  @Published var loopEnd: Double = 0.6
  @Published var isPlaying = false

  private let speed: Double = 1
  let measures: [Measure]

  private var timerCancellable: AnyCancellable?
  private var cancellables: Set<AnyCancellable> = []
  private let updateInterval: TimeInterval = 1/60
  private let positionIncrement: Double = 0.001

  init(measures: [Measure] = stub()) {
    self.measures = measures

    $isPlaying.sink { [weak self] isPlaying in
      isPlaying ? self?.startTimer() : self?.stopTimer()
    }.store(in: &cancellables)
  }

  func play() {
    isPlaying = true
  }

  func pause() {
    isPlaying = false
  }

  func stop() {
    isPlaying = false
    currentPosition = loopStart
  }

  private func startTimer() {
    timerCancellable = Timer.publish(every: updateInterval, on: .main, in: .common)
      .autoconnect()
      .sink { [weak self] _ in self?.updatePlayback() }
  }

  private func stopTimer() {
    timerCancellable?.cancel()
    timerCancellable = nil
  }

  private func updatePlayback() {
    var newPosition = currentPosition + (speed * positionIncrement)

    if newPosition >= loopEnd {
      newPosition = loopStart
    }

    currentPosition = max(loopStart, min(loopEnd, newPosition))
  }


}

private func stub() -> [Measure] {
  [
    Measure(
      id: 0,
      notes: [
        Note(string: 5, fret: 0, position: 0),
        Note(string: 2, fret: 3, position: 0.5),
      ]
    ),
    Measure(
      id: 1,
      notes: [
        Note(string: 4, fret: 0, position: 0.25),
        Note(string: 1, fret: 6, position: 0.75)
      ]
    ),
    Measure(
      id: 2,
      notes: [
        Note(string: 5, fret: 0, position: 0)
      ]
    ),
    Measure(
      id: 3,
      notes: [
        Note(string: 3, fret: 7, position: 0.5)
      ]
    ),
    Measure(
      id: 4,
      notes: [
        Note(string: 4, fret: 8, position: 0.25)
      ]
    )
  ]
}
