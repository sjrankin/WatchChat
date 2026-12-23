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
                self.InternalMessage("Error extracting text.")
            }
            return
        }
        Task
        {
            @MainActor in
            self.HandleMessage(text)
        }
    }
    
    nonisolated func session(_ session: WCSession, didFinish userInfoTransfer: WCSessionUserInfoTransfer, error: (any Error)?)
    {
        if let Message = error?.localizedDescription
        {
            Task
            {
                @MainActor in
                self.InternalMessage("Transfer error: \(Message)")
            }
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
                self.InternalMessage("Error extracting text.")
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
                self.InternalMessage("Error extracting text.")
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
                self.InternalMessage("Error extracting text.")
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
                                FGColor: .yellow)
            }
        }
    }
    
    // MARK: - Message handling
    
    func SendText(_ text: String)
    {
        InternalMessage(text)
        
        let session = WCSession.default
        guard session.activationState == .activated else
        {
            InternalMessage("Session not active", FGColor: .yellow)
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
    }
    
    @MainActor func InternalMessage(_ Raw: String, FGColor TextColor: Color = .white)
    {
        self.Received.append(TextMessage(Message: Raw, FGColor: TextColor, BGColor: .yellow,
                                         Primary: false, MessageSource: .Internal))
    }
    
    @MainActor func HandleMessage(_ Raw: String)
    {
        self.Received.append(TextMessage(Message: Raw, FGColor: .white, BGColor: .black,
                                         Primary: true, MessageSource: .Remote))
    }
}
