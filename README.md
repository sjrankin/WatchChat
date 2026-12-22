# WatchChat
Stuart Rankin\
December 2026

## Summary
Program to test sending text to and from an Apple Watch and an iPhone. Makes extensive use of WCSession. The primary goal of this project was to practice working with code that runs on Watches. Secondary was to work on code that talked to Watches.

No AI was used in the generation of this code (but extensive searches were done for some areas I was unfamiliar with).

The project has two targets:
1. iOS
2. watchOS

The iOS app is only present to provide a source of messages to send to the Watch, and a sink for messages sent by the Watch. The watchOS app is where I tested things and learned new things. One thing I learned was default watchOS list items are quite large (to provide enough space for tapping. In the app, tapping is ignored, so I reduced the height.
