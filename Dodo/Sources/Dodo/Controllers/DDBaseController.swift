//
//  DDBaseController.swift
//  
//
//  Created by Noah Little on 19/11/2022.
//

import SwiftUI
import DodoC

final class DDBaseController: UIViewController {
    private let hostingController = LSPresentableHostingController(rootView: Container())

    override func _canShowWhileLocked() -> Bool {
        return true
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = nil
        hostingController.view.backgroundColor = nil
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        addChild(hostingController)
        view.addSubview(hostingController.view)
        hostingController.didMove(toParent: self)
        // Pin the hosting view immediately. Waiting until viewDidAppear left it
        // unconstrained for the first lock screen layout pass, so the bottom
        // content sat too low and was clipped by the screen edge until a
        // scroll forced another layout pass.
        setupConstrains()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }
    
    // The lock screen only asks its direct children for Always-On updates, so pass them on to SwiftUI.
    override func _timelines(for dateInterval: DateInterval) -> [Any] {
        hostingController._timelines(for: dateInterval)
    }
    
    // iOS prepares several frames ahead of time, so use the frame's date and not the current one.
    // It sends nil when the screen wakes.
    override func _update(with frameSpecifier: BLSAlwaysOnFrameSpecifier?) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            LocalState.shared.alwaysOnDate = frameSpecifier?.presentationInterval.start
        }
        hostingController._update(with: frameSpecifier) {}
        // Frames are captured as soon as this returns, so draw now.
        hostingController.view.setNeedsLayout()
        hostingController.view.layoutIfNeeded()
    }
    
    private var trailingConstraint: NSLayoutConstraint?

    func setupConstrains() {
        // Activate once; re-adding a fresh set on every appearance stacked
        // duplicate constraints and left the first frame unconstrained.
        if trailingConstraint == nil {
            let trailing = hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
            trailingConstraint = trailing
            NSLayoutConstraint.activate([
                hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
                hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                trailing
            ])
        }
        trailingConstraint?.isActive = !LocalState.shared.isLandscape
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }
}
