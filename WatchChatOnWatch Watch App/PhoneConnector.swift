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
    var MostRecentError: String? = nil
    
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
    
    func session(_ session: WCSession, didReceiveMessage message: [String: Any])
    {
        HandleMessage(message)
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String: Any],
                 replyHandler: @escaping ([String: Any]) -> Void)
    {
        HandleMessage(message)
        replyHandler([Constants.StatusKey: Constants.ReceivedStatus])
    }
    
    func session(_ session: WCSession, didReceiveUserInfo UserInfo: [String: Any] = [:])
    {
        HandleMessage(UserInfo)
    }
    
    func session(_ session: WCSession, didReceiveApplicationContext Context: [String: Any])
    {
        HandleMessage(Context)
    }
    
    func session(_ session: WCSession, activationDidCompleteWith State: WCSessionActivationState,
                 error: Error?)
    {
        if let error
        {
            InternalMessage("WCSession activation failed: \(error.localizedDescription)",
                            FGColor: .yellow, IsRemote: false)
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
        
        let Payload: [String: Any] = [Constants.TextKey: text]
        
        if session.isReachable
        {
            session.sendMessage(Payload, replyHandler: nil)
            {
                error in
                DispatchQueue.main.async
                {
                    self.MostRecentError = error.localizedDescription
                }
            }
        }
        else
        {
            session.transferUserInfo(Payload)
        }
        InternalMessage(text, IsRemote: false)
    }
    
    func InternalMessage(_ Raw: String, FGColor TextColor: Color = .white, IsRemote FromRemote: Bool)
    {
        DispatchQueue.main.async
        {
            self.Received.append(TextMessage(Message: Raw, IsRemote: FromRemote, FGColor: TextColor))
        }
    }
    
    func HandleMessage(_ Raw: [String: Any])
    {
        if let message = Raw[Constants.TextKey] as? String
        {
            DispatchQueue.main.async
            {
                self.Received.append(TextMessage(Message: message, IsRemote: true, FGColor: .white))
            }
        }
    }
}

/// Message structure for received (and internal) messages.
struct TextMessage: Identifiable, Equatable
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
