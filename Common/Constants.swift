//
//  Constants.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/23/26.
//

import Foundation

class Constants
{
    /// Key in the dictionary used to transfer messages that points to the actual message.
    nonisolated static let TextKey = "text"
    
    /// Key in the dictionary used to transfer messages that points to status data.
    nonisolated static let StatusKey = "status"
    
    /// Status value for received messages.
    nonisolated static let ReceivedStatus = "received"
}

/// Needed to be able to call a reply handler in a WCSession when the delegate is nonisolated and in a Task.
nonisolated struct UncheckedReplyHandler: @unchecked Sendable
{
    let reply: ([String: Any]) -> Void
}
