//  ContentView.swift

import SwiftUI
import tcic_ios

final class TCICUIEventHandler: UIEventCallback {
    var onOpenHeaderMorePanel: (() -> Void)?
    var onSwitchLayoutOrientation: (() -> Void)?

    func onUIEvent(eventName: String, widgetId: String?, data: [String: Any]) {
        print("Received UI Event: \(eventName), widgetId: \(widgetId ?? "nil")")
        switch eventName {
        case "switchLayoutOrientation":
            onSwitchLayoutOrientation?()
        case "openHeaderMorePanel":
            onOpenHeaderMorePanel?()
        default:
            return
        }
    }
}

struct ContentView: View {
    @State private var callback = TCICCallback()
    @State private var uiEventHandler = TCICUIEventHandler()
    @State private var currentMorePanelContext: HeaderMorePanelContext?

    var body: some View {
        NavigationView {
            ZStack {
                ClassroomSetupWizardView { classroomInfo in
                    handleGotoRoomPage(classroomInfo: classroomInfo)
                }
                .onAppear(perform: configureTCICCallbacks)
            }
        }
    }

    private func configureTCICCallbacks() {
        callback.afterExitedClassBlock = {
            print("afterExitedClass called - page will auto close")
        }
        callback.onJoinedClassFailedBlock = {
            print("joined class failed")
        }
        callback.onClassStartedBlock = {
            print("class started")
            TCICManager.shared.updateMainViewComponentConfig(nil)
        }
        callback.onClassEndDialogRequestedBlock = { closeClass in
            presentClassEndDialog(closeClass: closeClass)
        }
        uiEventHandler.onSwitchLayoutOrientation = {
            print("switchLayoutOrientation button clicked!")
            TCICManager.shared.switchLayoutOrientation()
        }
        uiEventHandler.onOpenHeaderMorePanel = {
            print("header more button clicked!")
            presentHeaderMorePanel()
        }
        TCICManager.shared.setUIEventCallback(uiEventHandler)
        TCICManager.shared.setCallback(callback)
    }

    private func handleGotoRoomPage(classroomInfo: ClassroomInfo) {
        let context = HeaderMorePanelContext(
            roomId: classroomInfo.roomId,
            userId: classroomInfo.userId
        )
        currentMorePanelContext = context
        let config = TCICConfig(
            token: classroomInfo.token,
            classId: classroomInfo.roomId,
            userId: classroomInfo.userId,
            headerComponentConfig: makeHeaderConfig(),
            messageComponentConfig: makeMessageComponentConfig(),
            basicConfig: makeBasicConfig(),
            membersComponentConfig: makeMembersComponentConfig(),
            layoutConfig: makeLayoutConfig(context: context),
            mainViewComponentConfig: makeMainViewComponentConfig()
        )

        TCICManager.shared.setConfig(config)
        openTCICPage()
    }

    private func makeHeaderConfig() -> TCICHeaderComponentConfig {
        let headerConfig = TCICHeaderComponentConfig()

        headerConfig.showClassLogo = true
        headerConfig.showNetworkStatus = false
        headerConfig.showClassInfo = false
        headerConfig.showQuitButton = false
        headerConfig.showLeftQuitButton = true
        headerConfig.portraitHeaderLayout = 0
        headerConfig.headerActionsTailBuilderJson = headerMoreButtonBuilderJson
        return headerConfig
    }

    private func makeBasicConfig() -> TCICBasicConfig {
        let basicConfig = TCICBasicConfig(
            autoStartClass: false,
            allowEarlyEnter: true,
            allowPipMode: false
        )
        basicConfig.teacherVideoFloating = true
        return basicConfig
    }

    private func makeMessageComponentConfig() -> TCICMessageComponentConfig {
        let messageComponentConfig = TCICMessageComponentConfig()
        messageComponentConfig.inputExtraActionsBuilderJson = messageMoreButtonBuilderJson
        return messageComponentConfig
    }

    private func makeMembersComponentConfig() -> TCICMembersComponentConfig {
        let membersComponentConfig = TCICMembersComponentConfig()
        membersComponentConfig.teacherRoleBackgroundColor = "#ff0000"
        return membersComponentConfig
    }

    private func makeMainViewComponentConfig() -> TCICMainViewComponentConfig {
        let mainViewComponentConfig = TCICMainViewComponentConfig()
        mainViewComponentConfig.mainViewBuilder = {
            MainViewNativeViewCreator(messenger: TCICManager.shared.Tengine.binaryMessenger)
        }
        return mainViewComponentConfig
    }

    private func makeLayoutConfig(context: HeaderMorePanelContext) -> TCICLayoutConfig {
        let portraitLayoutConfig = PortraitLayoutConfig(
            componentConfig: [
                LayoutPosition.custom2.rawValue: makeEvaluationButtonComponent(
                    context: context,
                    bottomOffset: 128
                )
            ]
        )
        let landscapeLayoutConfig = LandscapeLayoutConfig(
            componentConfig: [
                LayoutPosition.custom2.rawValue: makeEvaluationButtonComponent(
                    context: context,
                    bottomOffset: 92
                )
            ]
        )
        return TCICLayoutConfig(
            landscapeLayoutConfig: landscapeLayoutConfig,
            portraitLayoutConfig: portraitLayoutConfig,
            enableFloatingAutoHide: false,
            showDebugBounds: false
        )
    }

    private func makeEvaluationButtonComponent(
        context: HeaderMorePanelContext,
        bottomOffset: Double
    ) -> ComponentConfig {
        ComponentConfig(
            type: .custom,
            isFloating: true,
            isDraggable: true,
            dragSnapToEdge: true,
            hasAnimation: true,
            animationDuration: 220,
            animationType: .fadeScale,
            width: 72,
            height: 72,
            bottom: bottomOffset,
            right: 16,
            builder: {
                TCICEvaluationButtonViewCreator(
                    messenger: TCICManager.shared.Tengine.binaryMessenger
                ) {
                    self.presentFeedbackDialog(context: context)
                }
            },
            isShow: true
        )
    }

    private func openTCICPage() {
        guard
            let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let rootVC = windowScene.windows.first?.rootViewController
        else {
            return
        }
        TCICManager.shared.openTCICPage(from: rootVC)
    }

    private func presentHeaderMorePanel() {
        guard
            let context = currentMorePanelContext,
            let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let presenter = windowScene.windows.first?.rootViewController?.topMostPresentedViewController()
        else {
            print("[TCIC] Missing context or presenter for more panel")
            return
        }
        let panelViewController = TCICMorePanelViewController(context: context)
        panelViewController.modalPresentationStyle = .overFullScreen
        presenter.present(panelViewController, animated: false)
    }

    private func presentFeedbackDialog(context: HeaderMorePanelContext) {
        guard
            let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let presenter = windowScene.windows.first?.rootViewController?.topMostPresentedViewController()
        else {
            print("[TCIC] Missing presenter for feedback dialog")
            return
        }
        let feedbackDialog = TCICFeedbackDialogViewController(context: context)
        feedbackDialog.modalPresentationStyle = .overFullScreen
        presenter.present(feedbackDialog, animated: false)
    }

    private func presentClassEndDialog(closeClass: @escaping () -> Void) {
        guard
            let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let presenter = windowScene.windows.first?.rootViewController?.topMostPresentedViewController()
        else {
            print("[TCIC] Missing presenter for class end dialog")
            closeClass()
            return
        }
        let alert = UIAlertController(
            title: "结束课堂",
            message: "确定要结束当前课堂吗？结束后所有学生将被移出课堂。",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "结束课堂", style: .destructive) { _ in
            closeClass()
        })
        presenter.present(alert, animated: true)
    }

    private var headerMoreButtonBuilderJson: String {
        """
        {
          "widget": "Touchable",
          "id": "header_more_button",
          "onClick": "openHeaderMorePanel",
          "child": {
            "widget": "Box",
            "width": 20,
            "height": 20,
            "alignment": "center",
            "child": {
              "widget": "Icon",
              "icon": "more_vert",
              "size": 18,
              "color": "#CFD4E5"
            }
          }
        }
        """
    }

    private var messageMoreButtonBuilderJson: String {
        """
        {
          "widget": "Touchable",
          "id": "message_more_button",
          "onClick": "openHeaderMorePanel",
          "child": {
            "widget": "Box",
            "width": 20,
            "height": 20,
            "alignment": "center",
            "child": {
              "widget": "Icon",
              "icon": "more_vert",
              "size": 18,
              "color": "#CFD4E5"
            }
          }
        }
        """
    }
}

#Preview {
    ContentView()
}
