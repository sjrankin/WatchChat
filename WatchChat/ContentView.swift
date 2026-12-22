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
    @State var Connected: Bool = false
    @State var EnableMessageUI: Bool = false
    @State var ConnectMessage: String = "Tap Connect to start"
    
    var body: some View
    {
        VStack(alignment: .leading)
        {
            HStack
            {
                Button("Connect")
                {
                    //Look for iOS instance to connect to
                    if !Connected
                    {
                        if !Connector.CounterpartInstalled
                        {
                            EnableMessageUI = false
                            ConnectMessage = "No Watch App found"
                            let _ = print("No counterpart app on watch")
                        }
                        else
                        {
                            let _ = print("CV: \(ObjectIdentifier(Connector))")
                            EnableMessageUI = true
                            let _ = print("Counterpart app available")
                        }
                    }
                }
                .buttonStyle(.glassProminent)
                Spacer()
                if !ConnectMessage.isEmpty
                {
                    Text(ConnectMessage)
                }
            }
            .padding()
            HStack
            {
                TextField("Enter message", text: $Message)
                    .onSubmit
                {
                    if !Message.isEmpty
                    {
                        let _ = print("Send \(Message)")
                        do
                        {
                            try Connector.SendMessageToWatch(Message)
                        }
                        catch
                        {
                            print("Error returned from sending to watch")
                        }
                        Message = ""
                    }
                }
                .disabled(!EnableMessageUI)
                .frame(width: 200)
                .padding(.trailing)
                Button("Send")
                {
                    if !Message.isEmpty
                    {
                        let _ = print("Send \(Message)")
                        do
                        {
                            try Connector.SendMessageToWatch(Message)
                        }
                        catch
                        {
                            print("Error returned from sending to watch")
                        }
                        Message = ""
                    }
                }
                .disabled(!EnableMessageUI)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.bottom)
            List(Connector.Received.reversed())
            {
                SomeMessage in
                Text(SomeMessage.Message)
            }
            .border(Color.secondary)
            .padding()

            Spacer()
        }
    }
    
    func SendMessage(_ Message: String)
    {
        do
        {
            try Connector.SendMessageToWatch(Message)
        }
        catch WatchErrors.NotActivated
        {
            let _ = print("Watch connector not activated.")
        }
        catch WatchErrors.EmptySourceMessage
        {
            let _ = print("You may not send empty messages")
        }
        catch
        {
            let _ = print("Unexpected error: \(error)")
        }
    }
}

#Preview
{
    ContentView(Connector: WatchConnector.Shared)
}
