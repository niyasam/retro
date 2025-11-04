# Retro

A social network where connections are made physically.

## Concept

- **Physical connections**: Users must meet in person and touch phones together (NFC) to "paperclip" and connect
- **Network growth**: As your friends paperclip with others, you gain visibility into their networks
- **Chronological feeds**: No algorithms, just raw, authentic content in the order it was posted
- **Degrees of separation**: See how you're connected to people in your network

## Tech Stack

- **iOS**: Swift + SwiftUI
- **Backend**: Supabase (PostgreSQL, Auth, Storage)
- **NFC**: CoreNFC for physical connections

## Project Structure

```
retro/
├── RetroApp/           # iOS app
│   ├── Models/        # Data models
│   ├── Views/         # SwiftUI views
│   ├── Services/      # Business logic
│   └── ViewModels/    # View state management
└── supabase/          # Database schema
```

## Setup

### 1. Supabase Setup

1. Create a new Supabase project at https://supabase.com
2. Run the SQL in `supabase/schema.sql` in your Supabase SQL editor
3. Copy your Supabase URL and anon key
4. Update `RetroApp/Services/SupabaseService.swift` with your credentials:
   ```swift
   let supabaseURL = URL(string: "YOUR_SUPABASE_URL")!
   let supabaseKey = "YOUR_SUPABASE_ANON_KEY"
   ```

### 2. iOS Setup

1. Open Xcode
2. Create a new iOS App project named "Retro"
3. Copy all files from `RetroApp/` into your Xcode project
4. Add the Supabase Swift package:
   - File → Add Package Dependencies
   - Enter: `https://github.com/supabase/supabase-swift`
   - Select version 2.0.0 or higher
5. Enable NFC capability:
   - Select your target → Signing & Capabilities
   - Click "+ Capability"
   - Add "Near Field Communication Tag Reading"
6. Add NFC usage description to Info.plist:
   ```xml
   <key>NFCReaderUsageDescription</key>
   <string>Retro uses NFC to paperclip with friends when you meet in person</string>
   ```
7. Add NFC entitlement file (create `Retro.entitlements`):
   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
   <plist version="1.0">
   <dict>
       <key>com.apple.developer.nfc.readersession.formats</key>
       <array>
           <string>NDEF</string>
       </array>
   </dict>
   </plist>
   ```

### 3. Run

1. Build and run on a physical iPhone (NFC doesn't work in simulator)
2. Create an account
3. Meet up with a friend who also has the app
4. Both users tap "Start Paperclip" and hold phones together
5. Start sharing content!

## Features

### ✅ Implemented
- User authentication (Supabase Auth)
- Physical "paperclip" connections via NFC
- Network graph with degrees of separation
- Chronological feed
- Profile viewing
- Text and image posts

### 🚧 Coming Soon
- Video posts
- Push notifications
- Profile editing
- User search (within your network)
- Block/report functionality
- Direct messaging

## Database Schema

### Tables
- **users**: User profiles
- **paperclips**: Direct connections between users
- **network_graph**: Cached view of network visibility (BFS)
- **posts**: User-generated content

See [supabase/schema.sql](supabase/schema.sql) for full schema and RLS policies.

## Contributing

This is a personal project, but feel free to fork and build your own version!

## License

MIT
