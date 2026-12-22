//
//  WatchChatApp.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/22/26.
//

import SwiftUI

@main
struct WatchChatApp: App
{
    var body: some Scene
    {
        WindowGroup
        {
            ContentView(Connector: WatchConnector.Shared)
        }
    }
}
