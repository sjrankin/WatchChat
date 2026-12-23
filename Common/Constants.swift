//
//  Constants.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/23/26.
//

import Foundation

class Constants
{
    /// Key in the dictionary used to transfer messages that points to the
    /// actual message.
    nonisolated static let TextKey = "text"
    
    /// Key in the dictionary used to transfer messages that points to
    /// status data.
    nonisolated static let StatusKey = "status"
    
    /// Status value for received messages.
    nonisolated static let ReceivedStatus = "received"
}

