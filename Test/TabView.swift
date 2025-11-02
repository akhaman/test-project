//
//  TabView.swift
//  Test
//
//  Created by Akhmadeev Ruslan on 02.11.2025.
//

import UIKit

final class TabView: UIView {
  private let measures: [Measure]
  private let numberOfStrings: Int

  private lazy var stringViews: [UIView] = {
    (0 ..< numberOfStrings).map { _ in
      let view = UIView()
      view.backgroundColor = .systemGray.withAlphaComponent(0.3)
      return view
    }
  }()

  private lazy var noteLabels: [UILabel] = {
    measures.flatMap { measure in
      measure.notes.map { note in
        let label = UILabel()
        label.font = .boldSystemFont(ofSize: 14)
        label.textColor = .label
        label.text = "\(note.fret)"
        label.textAlignment = .center
        return label
      }
    }
  }()

  init(measures: [Measure], numberOfString: Int) {
    self.measures = measures
    self.numberOfStrings = numberOfString
    super.init(frame: .zero)
    setupView()
  }

  override func layoutSubviews() {
    super.layoutSubviews()

    let availableWidth = bounds.width - 20 * 2
    let measureWidth = availableWidth / CGFloat(measures.count)

    for (index, stringView) in stringViews.enumerated() {
      let yPosition = 80 + CGFloat(index) * 12
      stringView.frame = CGRect(x: 20, y: yPosition, width: availableWidth, height: 1)
    }

    var labelIndex = 0

    for (measureIndex, measure) in measures.enumerated() {
      let measureX = 20 + CGFloat(measureIndex) * measureWidth

      for note in measure.notes {
        let noteX = measureX + CGFloat(note.position) * measureWidth
        let noteY = 80 + CGFloat(note.string) * 12

        let noteLabel = noteLabels[labelIndex]
        noteLabel.frame = CGRect(x: noteX - 8, y: noteY - 8, width: 16, height: 16)
        labelIndex += 1
      }
    }
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  private func setupView() {
    backgroundColor = .clear
    isUserInteractionEnabled = false
    stringViews.forEach { addSubview($0) }
    noteLabels.forEach { addSubview($0) }
  }

  func xPositionForGlobalPosition(_ position: Double) -> CGFloat {
    let availableWidht = bounds.width - 20 * 2
    return 20 + CGFloat(position) * availableWidht
  }
}
