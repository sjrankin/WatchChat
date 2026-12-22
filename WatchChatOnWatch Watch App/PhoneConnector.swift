//
//  PhoneConnector.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/22/26.
//

import Foundation
import WatchConnectivity
import Observation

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
            print("WCSession is supported")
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
        replyHandler(["status": "received"])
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
            print("WCSession activation failed: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Message handling
    
    func SendText(_ text: String)
    {
        let session = WCSession.default
        guard session.activationState == .activated else
        {
            MostRecentError = "Session not active"
            return
        }
        
        let Payload: [String: Any] = ["text": text]
        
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
    }
    
    func HandleMessage(_ Raw: [String: Any])
    {
        if let message = Raw["text"] as? String
        {
            print("Message=\(message)")
            DispatchQueue.main.async
            {
                self.Received.append(TextMessage(Message: message))
            }
        }
    }
}

struct TextMessage: Identifiable, Equatable
{
    let id = UUID()
    var Message: String
}
