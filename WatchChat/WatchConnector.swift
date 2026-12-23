//
//  WatchConnector.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/22/26.
//

import Foundation
import WatchConnectivity
import Observation
import SwiftUI

@MainActor @Observable class WatchConnector: NSObject, WCSessionDelegate
{
    static let Shared = WatchConnector()
    var Received: [TextMessage] = []
    
    override private init()
    {
        super.init()
        if WCSession.isSupported()
        {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }
    
    nonisolated func session(_ session: WCSession,
                             activationDidCompleteWith activationState: WCSessionActivationState,
                             error: Error?)
    {
        let State = activationState
        let ErrorMessage = error?.localizedDescription
        
        Task
        {
            @MainActor in
            if let ErrorMessage
            {
                self.SystemMessage("Activation error: \(ErrorMessage)", WithBGColor: .red)
            }
            else
            {
                var StatusMessage: String = ""
                var StatusColor: Color = .white
                switch State
                {
                    case .activated:
                        StatusMessage = "Session active"
                        StatusColor = .green
                    case .notActivated:
                        StatusMessage = "Session not activated"
                        StatusColor = .yellow
                    case .inactive:
                        StatusMessage = "Session inactive"
                        StatusColor = .red
                    @unknown default:
                        StatusMessage = "unknown"
                        StatusColor = .gray
                }
                self.SystemMessage(StatusMessage, WithBGColor: StatusColor)
            }
        }
    }
    
    nonisolated func sessionDidBecomeInactive(_ session: WCSession)
    {
    }
    
    nonisolated func sessionDidDeactivate(_ session: WCSession)
    {
        WCSession.default.activate()
    }
    
    nonisolated func session(_ session: WCSession,
                             didFinish userInfoTransfer: WCSessionUserInfoTransfer,
                             error: (any Error)?)
    {
        if let Message = error?.localizedDescription
        {
            Task
            {
                @MainActor in
                self.SystemMessage("Transfer error: \(Message)",
                                   WithBGColor: .yellow)
            }
        }
    }
    
    nonisolated func session(_ session: WCSession,
                             didReceiveMessage message: [String: Any])
    {
        guard let text = message[Constants.TextKey] as? String else
        {
            Task
            {
                @MainActor in
                self.SystemMessage("Error extracting text from Watch",
                                   WithBGColor: .yellow)
            }
            return
        }
        Task
        {
            @MainActor in
            self.HandleMessage(text)
        }
    }
    
    nonisolated func session(_ session: WCSession,
                             didReceiveMessage message: [String: Any],
                             replyHandler: @escaping ([String: Any]) -> Void)
    {
        guard let text = message[Constants.TextKey] as? String else
        {
            Task
            {
                @MainActor in
                self.SystemMessage("Error extracting text from watch",
                                   WithBGColor: .yellow)
            }
            return
        }
        let WrappedReply = UncheckedReplyHandler(reply: replyHandler)
        Task
        {
            @MainActor in
            self.HandleMessage(text)
            // The reply isn't currently used but it will be in the future.
            WrappedReply.reply([Constants.StatusKey: Constants.ReceivedStatus])
        }
    }
    
    nonisolated func session(_ session: WCSession,
                             didReceiveUserInfo UserInfo: [String: Any] = [:])
    {
        guard let text = UserInfo[Constants.TextKey] as? String else
        {
            Task
            {
                @MainActor in
                self.SystemMessage("Error extracting text from watch",
                                   WithBGColor: .yellow)
            }
            return
        }
        Task
        {
            @MainActor in
            self.HandleMessage(text)
        }
    }
    
    nonisolated func session(_ session: WCSession,
                             didReceiveApplicationContext Context: [String: Any])
    {
        guard let text = Context[Constants.TextKey] as? String else
        {
            Task
            {
                @MainActor in
                self.SystemMessage("Error extracting text from watch",
                                   WithBGColor: .yellow)
            }
            return
        }
        Task
        {
            @MainActor in
            self.HandleMessage(text)
        }
    }
    
    var CounterpartInstalled: Bool
    {
        return WCSession.default.isWatchAppInstalled
    }
    
    func SendMessageToWatch(_ Message: String) throws
    {
        if Message.count < 1
        {
            SystemMessage("Empty message - nothing sent.", WithFGColor: .black,
                          WithBGColor: .yellow)
            throw WatchErrors.EmptySourceMessage
        }
        
        // Display the message so the user knows what he said.
        SystemMessage(Message, WithBGColor: Color(uiColor: .lightGray),
                      IsPrimary: true)
        
        guard WCSession.default.activationState == .activated else
        {
            SystemMessage("Session not active. Message not sent.",
                          WithFGColor: .black,
                          WithBGColor: .yellow)
            throw WatchErrors.NotActivated
        }
        
        let Payload = [Constants.TextKey: Message]
        
        if WCSession.default.isReachable
        {
            // Send message immediately - the Watch app is running
            // in the foreground.
            WCSession.default.sendMessage(Payload, replyHandler: nil)
            {
                @Sendable _ in
                WCSession.default.transferUserInfo(Payload)
            }
        }
        else
        {
            if !CounterpartInstalled
            {
                SystemMessage("No remote app on Watch.", WithBGColor: .yellow)
                throw WatchErrors.NoRemoteApp
            }
            else
            {
                // Send message which will be queued on the Watch app.
                SystemMessage("Queueing message on watch.",
                              WithBGColor: Color(uiColor: .lightGray))
                WCSession.default.transferUserInfo(Payload)
            }
        }
    }
    
    /// Handle a received message.
    /// - Parameter Raw: Message from the remote instance.
    func HandleMessage(_ Raw: String)
    {
        self.Received.append(TextMessage(Message: Raw,
                                         FGColor: .black,
                                         BGColor: Color.white,
                                         Primary: true,
                                         MessageSource: .Remote))
    }
    
    func SystemMessage(_ Raw: String, WithFGColor: Color = .black,
                       WithBGColor: Color, IsPrimary: Bool = false)
    {
        self.Received.append(TextMessage(Message: Raw,
                                         FGColor: WithFGColor,
                                         BGColor: WithBGColor,
                                         Primary: IsPrimary,
                                         MessageSource: .Internal))
    }
}

