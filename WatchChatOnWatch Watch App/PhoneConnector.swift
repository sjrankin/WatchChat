//
//  PhoneConnector.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/22/26.
//

import Foundation
import WatchConnectivity
import Observation
import SwiftUI

@Observable class PhoneConnector: NSObject, WCSessionDelegate
{
    static let Shared = PhoneConnector()
    var Received = [TextMessage]()
    
    private override init()
    {
        super.init()
        if WCSession.isSupported()
        {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    // MARK: - Delegate methods
    
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any])
    {
        guard let text = message[Constants.TextKey] as? String else
        {
            Task
            {
                @MainActor in
                self.InternalMessage("Error extracting text.", IsRemote: false)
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
                self.InternalMessage("Error extracting text.", IsRemote: false)
            }
            return
        }
        let WrappedReply = UncheckedReplyHandler(reply: replyHandler)
        Task
        {
            @MainActor in
            self.HandleMessage(text)
            // The reply isn't used by the receiver but it will be in the future.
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
                self.InternalMessage("Error extracting text.", IsRemote: false)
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
                self.InternalMessage("Error extracting text.", IsRemote: false)
            }
            return
        }
        Task
        {
            @MainActor in
            self.HandleMessage(text)
        }
    }
    
    nonisolated func session(_ session: WCSession, activationDidCompleteWith State: WCSessionActivationState,
                 error: Error?)
    {
        if let error
        {
            Task
            {
                @MainActor in
                InternalMessage("WCSession activation failed: \(error.localizedDescription)",
                                FGColor: .yellow, IsRemote: false)
            }
        }
    }
    
    // MARK: - Message handling
    
    func SendText(_ text: String)
    {
        let session = WCSession.default
        guard session.activationState == .activated else
        {
            InternalMessage("Session not active", FGColor: .yellow, IsRemote: false)
            return
        }
        
        let Payload: [String: String] = [Constants.TextKey: text]
        
        if session.isReachable
        {
            session.sendMessage(Payload, replyHandler: nil)
            {
                @Sendable _ in
                WCSession.default.transferUserInfo(Payload)
            }
        }
        else
        {
            session.transferUserInfo(Payload)
        }
        InternalMessage(text, IsRemote: false)
    }
    
    @MainActor func InternalMessage(_ Raw: String, FGColor TextColor: Color = .white, IsRemote FromRemote: Bool)
    {
        self.Received.append(TextMessage(Message: Raw, FGColor: TextColor, BGColor: .yellow,
                                         Internal: true, Primary: false, IsRemote: false))
    }
    
    @MainActor func HandleMessage(_ Raw: String)
    {
        self.Received.append(TextMessage(Message: Raw, FGColor: .white, BGColor: .black,
                                         Internal: false, Primary: true, IsRemote: true))
    }
}

/// Message structure for received (and internal) messages.
struct TextMessageX: Identifiable, Equatable
{
    /// Required to participate in SwiftUI.
    let id = UUID()
    /// Message text.
    var Message: String
    /// If `true`, the message is from the companion app. Otherwise, it's from this app.
    var IsRemote: Bool
    /// Text color of the message when displayed.
    var FGColor: Color
}
