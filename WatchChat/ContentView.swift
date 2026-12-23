//
//  ContentView.swift
//  WatchChat
//
//  Created by Stuart Rankin on 12/22/26.
//

import SwiftUI

struct ContentView: View
{
    @State var Message: String = ""
    let Connector: WatchConnector
    
    var body: some View
    {
        VStack(alignment: .leading)
        {
            HStack
            {
                TextField("Enter message", text: $Message)
                    .onSubmit
                {
                    do
                    {
                        try Connector.SendMessageToWatch(Message)
                    }
                    catch
                    {
                        /// An error message was already presented in `SendMessageToWatch`.//                        Connector.InternalMessage("Error sending to Watch", WithColor: .accentColor)
                    }
                }
                Button("Send")
                {
                    do
                    {
                        try Connector.SendMessageToWatch(Message)
                    }
                    catch
                    {
                        /// An error message was already presented in `SendMessageToWatch`.
                    }
                }
                .buttonStyle(.glassProminent)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top)
            // Most recent messages at the top
            ScrollView
            {
                LazyVStack(spacing: 0)
                {
                    ForEach(Connector.Received.reversed())
                    {
                        SomeMessage in
                        MessageView(MessageText: SomeMessage.Message,
                                    FGColor: SomeMessage.FGColor,
                                    IsInternal: SomeMessage.Internal,
                                    IsPrimary: SomeMessage.Primary)
                        .background(SomeMessage.BGColor)
                        .fixedSize(horizontal: false, vertical: true)
                        Divider()
                    }
                }
            }
            .border(Color.secondary)
            .padding()
            Spacer()
        }
    }
}

#Preview
{
    ContentView(Connector: WatchConnector.Shared)
}
