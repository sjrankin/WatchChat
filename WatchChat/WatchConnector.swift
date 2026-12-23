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
    
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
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
                self.SystemMessage(State == .activated ? "Session activated" : "Session not activated",
                                   WithBGColor: State == .activated ? .green : .yellow)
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
    
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any])
    {
        guard let text = message[Constants.TextKey] as? String else
        {
            Task
            {
                @MainActor in
                self.SystemMessage("Error extracting text from Watch", WithBGColor: .yellow)
            }
            return
        }
        Task
        {
            @MainActor in
            self.HandleMessage(text)
        }
    }
    
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any],
                 replyHandler: @escaping ([String: Any]) -> Void)
    {
        guard let text = message[Constants.TextKey] as? String else
        {
            Task
            {
                @MainActor in
                self.SystemMessage("Error extracting text from watch", WithBGColor: .yellow)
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
    
    nonisolated func session(_ session: WCSession, didReceiveUserInfo UserInfo: [String: Any] = [:])
    {
        guard let text = UserInfo[Constants.TextKey] as? String else
        {
            Task
            {
                @MainActor in
                self.SystemMessage("Error extracting text from watch", WithBGColor: .yellow)
            }
            return
        }
        Task
        {
            @MainActor in
            self.HandleMessage(text)
        }
    }
    
    nonisolated func session(_ session: WCSession, didReceiveApplicationContext Context: [String: Any])
    {
        guard let text = Context[Constants.TextKey] as? String else
        {
            Task
            {
                @MainActor in
                self.SystemMessage("Error extracting text from watch", WithBGColor: .yellow)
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
    
    var IsPaired: Bool
    {
        return WCSession.default.isPaired
    }
    
    func SendMessageToWatch(_ Message: String) throws
    {
        if Message.count < 1
        {
            SystemMessage("Empty message - nothing sent.", WithFGColor: .black, WithBGColor: .yellow)
            throw WatchErrors.EmptySourceMessage
        }
        
        // Display the message so the user knows what he said.
        SystemMessage(Message, WithBGColor: Color(uiColor: .lightGray), IsPrimary: true)
        
        guard WCSession.default.activationState == .activated else
        {
            SystemMessage("Session not active. Message not sent.", WithFGColor: .black, WithBGColor: .yellow)
            throw WatchErrors.NotActivated
        }
        
        let Payload = [Constants.TextKey: Message]
        
        if WCSession.default.isReachable
        {
            // Send message immediately - the Watch app is running in the foreground.
            WCSession.default.sendMessage(Payload, replyHandler: nil)
            {
                @Sendable _ in
                WCSession.default.transferUserInfo(Payload)
            }
        }
        else
        {
            // Send message which will be queued on the Watch app.
            SystemMessage("Queueing message on watch.", WithBGColor: Color(uiColor: .lightGray))
            WCSession.default.transferUserInfo(Payload)
        }
    }
    
    /// Handle a received message.
    /// - Parameter Raw: Message from the remote instance.
    func HandleMessage(_ Raw: String)
    {
        DispatchQueue.main.async
        {
            self.Received.append(TextMessage(Message: Raw,
                                             FGColor: .black,
                                             BGColor: Color.white,
                                             Internal: false,
                                             Primary: true,
                                             IsRemote: true))
        }
    }
    
    func SystemMessage(_ Raw: String, WithFGColor: Color = .black,
                       WithBGColor: Color, IsPrimary: Bool = false,
                       MarkAsInternal: Bool = true)
    {
        DispatchQueue.main.async
        {
            self.Received.append(TextMessage(Message: Raw,
                                             FGColor: WithFGColor,
                                             BGColor: WithBGColor,
                                             Internal: MarkAsInternal,
                                             Primary: IsPrimary,
                                             IsRemote: false))
        }
    }
}

enum WatchErrors: Error
{
    case NotActivated
    case EmptySourceMessage
}

