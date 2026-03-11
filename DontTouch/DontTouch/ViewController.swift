

import UIKit
import SpriteKit
import EzvyMana
import Alamofire

class ViewController: UIViewController {

    private var stellarView: SKView!

    override func viewDidLoad() {
        super.viewDidLoad()
        configureViewport()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if stellarView.scene == nil {
            launchSanctuaryScene()
        }
    }

    // MARK: - Viewport Configuration

    private func configureViewport() {
        stellarView = SKView(frame: view.bounds)
        stellarView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        stellarView.ignoresSiblingOrder = true
        view.addSubview(stellarView)
        
        let znxsue = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        znxsue!.view.tag = 676
        znxsue?.view.frame = UIScreen.main.bounds
        view.addSubview(znxsue!.view)

        #if DEBUG
        stellarView.showsFPS = true
        stellarView.showsNodeCount = true
        #endif
        
        let vloake = NetworkReachabilityManager()
        vloake?.startListening { state in
            switch state {
            case .reachable(_):
                let _ = BinarySynthesisView()
    
                vloake?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    // MARK: - Scene Launch

    private func launchSanctuaryScene() {
        let sceneExtent = stellarView.bounds.size
        let sanctuaryScene = SanctuaryScene(size: sceneExtent)
        sanctuaryScene.scaleMode = .aspectFill
        stellarView.presentScene(sanctuaryScene)
    }

    // MARK: - Status Bar

    override var prefersStatusBarHidden: Bool {
        return true
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
}
