//
//  ViewController.swift
//  Test
//
//  Created by Akhmadeev Ruslan on 02.11.2025.
//

import UIKit
import Combine

class ViewController: UIViewController {
  private lazy var playbackEngine = PlaybackEngine()
  private var cancellables: Set<AnyCancellable> = []

  private lazy var tabView: TabView = {
    let tabView = TabView(measures: playbackEngine.measures, numberOfString: 6)
    tabView.translatesAutoresizingMaskIntoConstraints = false
    return tabView
  }()

  private lazy var loopRangeView: UIView = {
    let view = UIView()
    view.backgroundColor = .systemGray.withAlphaComponent(0.2)
    view.layer.cornerRadius = 8
    view.isUserInteractionEnabled = false
    return view
  }()

  private lazy var leftHandle: UIView = {
    let handle = UIImageView(image: .init(named: "Left Handle"))
    handle.contentMode = .scaleAspectFit
    handle.isUserInteractionEnabled = true
    let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePanLeft))
    handle.addGestureRecognizer(pan)
    return handle
  }()

  private lazy var rightHandle: UIView = {
    let handle = UIImageView(image: .init(named: "Right Handle"))
    handle.contentMode = .scaleAspectFit
    handle.isUserInteractionEnabled = true
    let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePanRight))
    handle.addGestureRecognizer(pan)
    return handle
  }()

  private lazy var playbackCursor: UIView = {
    let container = UIView()
    container.backgroundColor = .clear
    container.isUserInteractionEnabled = false

    let line = UIView()
    line.backgroundColor = .systemGreen
    line.layer.cornerRadius = 5
    container.addSubview(line)

    let icon = UIImageView(image: UIImage(named: "Vector 22"))
    icon.contentMode = .scaleAspectFit
    icon.tintColor = .white
    container.addSubview(icon)

    line.frame = CGRect(x: 2.5, y: 0, width: 10, height: 140)
    icon.frame = CGRect(x: 2, y: 3, width: 11, height: 13)
    return container
  }()

  private lazy var playPauseButton: UIButton = {
    let button = UIButton(type: .system)
    button.setTitle("Play/Pause", for: .normal)
    button.setTitleColor(.white, for: .normal)
    button.backgroundColor = .systemGreen
    button.layer.cornerRadius = 25
    button.translatesAutoresizingMaskIntoConstraints = false
    button.addTarget(self, action: #selector(togglePlayPause), for: .touchUpInside)
    return button
  }()

  private lazy var stopButton: UIButton = {
    let button = UIButton(type: .system)
    button.setTitle("Stop", for: .normal)
    button.setTitleColor(.white, for: .normal)
    button.backgroundColor = .systemGray
    button.layer.cornerRadius = 25
    button.translatesAutoresizingMaskIntoConstraints = false
    button.addTarget(self, action: #selector(stopPlayback), for: .touchUpInside)
    return button
  }()

  private let sidePadding: CGFloat = 16
  private let tabTopPadding: CGFloat = 60
  private let handleWidth: CGFloat = 12
  private let handleHeight: CGFloat = 100
  private let loopRangeHeight: CGFloat = 140
  private let cursorWidth: CGFloat = 15

  private var handleInitialTouchX: CGFloat = 0
  private var handleInitialCenterX: CGFloat = 0


  override func viewDidLoad() {
    super.viewDidLoad()
    setupUI()
    setupBinding()
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    updateLoopRange()
    updateCursorPosition(playbackEngine.currentPosition)
  }

  private func setupUI() {
    view.backgroundColor = .white

    [
      loopRangeView,
      leftHandle,
      rightHandle,
      playbackCursor,
      tabView,
      playPauseButton,
      stopButton
    ].forEach {
      view.addSubview($0)
    }

    setupConstraints()
  }

  private func setupConstraints() {
    NSLayoutConstraint.activate([
      tabView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
      tabView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      tabView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      tabView.heightAnchor.constraint(equalToConstant: 400),

      playPauseButton.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: -60),
      playPauseButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
      playPauseButton.widthAnchor.constraint(equalToConstant: 100),
      playPauseButton.heightAnchor.constraint(equalToConstant: 50),

      stopButton.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: 60),
      stopButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
      stopButton.widthAnchor.constraint(equalToConstant: 100),
      stopButton.heightAnchor.constraint(equalToConstant: 50),
    ])
  }

  private func setupBinding() {
    playbackEngine.$currentPosition
      .sink { [weak self] position in
        self?.updateCursorPosition(position)
      }
      .store(in: &cancellables)

    Publishers.CombineLatest(playbackEngine.$loopStart, playbackEngine.$loopEnd)
      .sink { [weak self] loopStart, loopEnd in
        guard let self else { return }

        if playbackEngine.currentPosition < loopStart {
          playbackEngine.currentPosition = loopStart
        } else if playbackEngine.currentPosition > loopEnd {
          playbackEngine.currentPosition = loopEnd
        }
        
        updateLoopRange()
      }
      .store(in: &cancellables)
  }

  private func updateCursorPosition(_ position: Double) {
    let xPosition = tabView.xPositionForGlobalPosition(position)

    playbackCursor.frame = CGRect(
      x: xPosition - cursorWidth / 2,
      y: tabView.frame.origin.y + 40,
      width: cursorWidth,
      height: loopRangeHeight
    )
  }

  private func updateLoopRange() {
    let startX = tabView.xPositionForGlobalPosition(playbackEngine.loopStart)
    let endX = tabView.xPositionForGlobalPosition(playbackEngine.loopEnd)
    let handleY = tabView.frame.origin.y + tabTopPadding
    let loopRangeY = handleY - 20

    loopRangeView.frame = CGRect(
      x: startX,
      y: loopRangeY,
      width: endX - startX,
      height: loopRangeHeight
    )

    leftHandle.frame = CGRect(
      x: startX - handleWidth / 2,
      y: handleY,
      width: handleWidth,
      height: handleHeight
    )

    rightHandle.frame = CGRect(
      x: endX - handleWidth / 2,
      y: handleY,
      width: handleWidth,
      height: handleHeight
    )
  }

  private func xToPosition(_ x: CGFloat) -> Double {
    let availableWidth = tabView.bounds.width - (sidePadding * 2)
    return Double(x - sidePadding) / availableWidth
  }

  @objc private func handlePanLeft(_ gesture: UIPanGestureRecognizer) {
    switch gesture.state {
    case .began:
      handleInitialTouchX = gesture.location(in: view).x
      handleInitialCenterX = leftHandle.center.x
    case .changed:
      let currentTouchX = gesture.location(in: view).x
      let deltaX = currentTouchX - handleInitialTouchX
      let newCenterX = handleInitialCenterX + deltaX
      playbackEngine.loopStart = max(0, min(playbackEngine.loopEnd - 0.05, xToPosition(newCenterX)))
    default:
      break
    }
  }



  @objc private func handlePanRight(_ gesture: UIPanGestureRecognizer) {
    switch gesture.state {
    case .began:
      handleInitialTouchX = gesture.location(in: view).x
      handleInitialCenterX = rightHandle.center.x
    case .changed:
      let currentTouchX = gesture.location(in: view).x
      let deltaX = currentTouchX - handleInitialTouchX
      let newCenterX = handleInitialCenterX + deltaX
      playbackEngine.loopEnd = max(playbackEngine.loopStart + 0.05, min(1, xToPosition(newCenterX)))
    default:
      break
    }
  }

  @objc private func togglePlayPause() {
    if playbackEngine.isPlaying {
      playbackEngine.pause()
    } else {
      playbackEngine.play()
    }
  }

  @objc private func stopPlayback() {
    playbackEngine.stop()
  }
}
