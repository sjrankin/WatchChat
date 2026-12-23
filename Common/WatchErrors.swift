//
//  WatchErrors.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/23/26.
//

import Foundation

/// Errors thrown by connectors.
enum WatchErrors: Error
{
    /// The WCSession has not been activated.
    case NotActivated
    /// The message to send is empty.
    case EmptySourceMessage
    /// No remote app detected.
    case NoRemoteApp
}

