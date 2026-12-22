//
//  WatchConnector.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/22/26.
//

import Foundation
import WatchConnectivity
import Observation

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
    
    func session(_ session: WCSession, activationDidCompleteWith: WCSessionActivationState,
                 error: Error?)
    {
    }
    
    func sessionDidBecomeInactive(_ session: WCSession)
    {
    }
    
    func sessionDidDeactivate(_ session: WCSession)
    {
        WCSession.default.activate()
    }
    
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any])
    {
        Task
        {
            @MainActor in
            self.HandleMessage(message)
        }
    }
    
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any],
                 replyHandler: @escaping ([String: Any]) -> Void)
    {
        Task
        {
            @MainActor in
            self.HandleMessage(message)
            replyHandler(["status": "received"])
        }
    }
    
    nonisolated func session(_ session: WCSession, didReceiveUserInfo UserInfo: [String: Any] = [:])
    {
        Task
        {
            @MainActor in
            self.HandleMessage(UserInfo)
        }
    }
    
    nonisolated func session(_ session: WCSession, didReceiveApplicationContext Context: [String: Any])
    {
        Task
        {
            @MainActor in
            self.HandleMessage(Context)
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
        guard WCSession.default.activationState == .activated else
        {
            throw WatchErrors.NotActivated
        }
        if Message.count < 1
        {
            throw WatchErrors.EmptySourceMessage
        }
        
        let Payload = ["text": Message]
        
        if WCSession.default.isReachable
        {
            WCSession.default.sendMessage(Payload, replyHandler: nil)
            {
                _ in
                WCSession.default.transferUserInfo(Payload)
            }
        }
        else
        {
            WCSession.default.transferUserInfo(Payload)
        }
    }
    
    func HandleMessage(_ Raw: [String: Any])
    {
        if let message = Raw["text"] as? String
        {
            print("WC: \(ObjectIdentifier(self))")
            print(">>>> Message=\(message)")
            DispatchQueue.main.async
            {
                self.Received.append(TextMessage(Message: message))
            }
        }
    }
}

enum WatchErrors: Error
{
    case NotActivated
    case EmptySourceMessage
}

struct TextMessage: Identifiable, Equatable
{
    let id = UUID()
    var Message: String
}
