# NFC Feature Documentation

## Tamil Overview (தமிழ் விளக்கம்)

### WebView எப்படி Load ஆகுது? 🌐

```dart
// 1. URL-ஐ construct பண்ணுது
String url = baseUrl + route.path;
// Example: 'https://nextjs-project-beta-three.vercel.app' + '/booking'

// 2. WebViewController உங்க mobile-ல browser மாதிரி load பண்ணுது
_webViewController.loadRequest(Uri.parse(url));

// 3. Website அந்த URL-ல இருக்குற web page-ஐ app-க்குள்ள காட்டுது
```

### NFC எப்படி வேலை செய்யுது? 📱

```
1. User NFC icon-ஐ tap பண்ணுது
   ↓
2. NFC Scanner screen open ஆகுது
   ↓
3. "Start NFC Scan" button press பண்ணுது
   ↓
4. Phone-ஐ NFC tag கிட்ட hold பண்ணுது
   ↓
5. Data automatically read & decode ஆகுது
   ↓
6. Mobile app-லேயே decoded data display ஆகுது ✅
```

## Features

### 1. **NFC Bottom Tab** 📱
- Bottom navigation bar-ல 5th tab-ஆ NFC icon
- Wave icon (📡) for easy recognition
- Opens dedicated NFC scanner screen

### 2. **NFC Scanner Screen** 🔍
- Full-screen NFC scanning interface
- Real-time scan status
- Beautiful wave animation
- Cancel option during scan

### 3. **Data Decoding** 🔓
- Automatically decodes NFC tag data
- Supports NDEF format
- JSON parsing support
- Plain text fallback

### 4. **Mobile App Display** 📊
- **Web-ல இல்ல - Mobile app-லேயே decode ஆகுது!**
- Shows all decoded data fields
- Key-value pair display
- Formatted and easy to read
- Scan again option

## Implementation Details

### Bottom Navigation Update
```dart
// 5 tabs: Home, Booking, Payment, History, NFC
final List<DashboardRoute> _routes = const [
  DashboardRoute(path: '/', label: 'Home', icon: Icons.home),
  DashboardRoute(path: '/booking', label: 'Booking', icon: Icons.calendar_today),
  DashboardRoute(path: '/payment', label: 'Payment', icon: Icons.payment),
  DashboardRoute(path: '/payment-history', label: 'History', icon: Icons.history),
  DashboardRoute(path: 'nfc', label: 'NFC', icon: Icons.nfc), // NEW!
];
```

### NFC Flow Logic
```dart
void _navigateToRoute(int index) {
  // Check if it's NFC route
  if (_routes[index].path == 'nfc') {
    _openNfcScanner(); // Opens native NFC screen
    return;
  }

  // Otherwise, load in WebView
  _webViewController.loadRequest(Uri.parse('$baseUrl${route.path}'));
}
```

## NFC Screen Features

### 1. **Availability Check** ✅
```dart
Future<void> _checkNfcAvailability() async {
  final isAvailable = await NfcManager.instance.isAvailable();
  // Shows error if NFC not supported
}
```

### 2. **Scanning Process** 📡
```dart
await NfcManager.instance.startSession(
  onDiscovered: (NfcTag tag) async {
    // Read NDEF data
    // Decode payload
    // Display in app
  },
);
```

### 3. **Data Parsing** 🔍
```dart
// 1. Decode NDEF payload
String _decodeNdefPayload(List<dynamic> payload) {
  final bytes = payload.skip(3).toList(); // Skip language code
  return utf8.decode(bytes.cast<int>());
}

// 2. Try JSON parsing
Map<String, dynamic>? _parseNfcData(String data) {
  try {
    return jsonDecode(data);
  } catch (e) {
    return {'text': data}; // Fallback to plain text
  }
}
```

## UI Components

### NFC Scanner Screen Layout
```
┌─────────────────────────────────┐
│  X  NFC Scanner                 │ ← AppBar with close button
├─────────────────────────────────┤
│                                 │
│        📡 NFC Wave Icon         │ ← Animated circle
│     (changes color when         │
│        scanning)                │
│                                 │
│   [Start NFC Scan Button]       │
│                                 │
│  ┌───────────────────────────┐  │
│  │ ✅ NFC Data Decoded       │  │ ← Decoded data card
│  │                           │  │
│  │ KEY: Value                │  │
│  │ KEY: Value                │  │
│  │                           │  │
│  │ [Scan Again Button]       │  │
│  └───────────────────────────┘  │
└─────────────────────────────────┘
```

### States

1. **Ready State**
   - Gray NFC icon
   - "Start NFC Scan" button visible

2. **Scanning State**
   - Blue NFC icon (animated)
   - Progress indicator
   - "Hold your device near an NFC tag..."
   - Cancel button

3. **Success State**
   - Green check icon
   - Decoded data displayed
   - "Scan Again" button

4. **Error State**
   - Error dialog
   - Clear error message

## Platform Configuration

### Android Setup

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.NFC" />

<uses-feature
    android:name="android.hardware.nfc"
    android:required="false" />
```

### iOS Setup

Add to `ios/Runner/Info.plist`:

```xml
<key>NFCReaderUsageDescription</key>
<string>We need NFC to scan tags</string>

<key>com.apple.developer.nfc.readersession.formats</key>
<array>
    <string>NDEF</string>
</array>
```

Enable NFC capability in Xcode:
1. Open project in Xcode
2. Select target → Signing & Capabilities
3. Click "+ Capability"
4. Add "Near Field Communication Tag Reading"

## Supported NFC Formats

✅ **NDEF (NFC Data Exchange Format)**
- Text records
- URI records
- JSON data

❌ **Not Supported** (can be added later)
- Mifare Classic
- ISO 15693
- FeliCa

## Example NFC Data Formats

### JSON Format
```json
{
  "id": "12345",
  "name": "John Doe",
  "type": "access_card",
  "timestamp": "2024-01-12T10:30:00Z"
}
```

### Plain Text
```
HELLO WORLD
```

### URL
```
https://example.com/verify?code=ABC123
```

## Error Handling

1. **NFC Not Available**
   - Shows unavailable screen
   - Clear message to user

2. **No NDEF Data**
   - Shows message: "NFC Tag detected but no NDEF data found"
   - Stops session gracefully

3. **Session Error**
   - Shows error dialog
   - Option to retry

## Testing

### Test with Android
1. Enable NFC in device settings
2. Tap NFC icon in bottom nav
3. Tap "Start NFC Scan"
4. Hold phone near NFC tag
5. Verify data appears

### Test with iOS
1. Ensure NFC capability is enabled in Xcode
2. Test on physical device (NFC not available on simulator)
3. Follow same steps as Android

### Test Error Cases
1. Disable NFC → Should show unavailable screen
2. Scan non-NDEF tag → Should show error message
3. Cancel during scan → Should stop cleanly

## Code Files

### New Files Created
1. `lib/features/nfc/presentation/nfc_scan_screen.dart` - NFC scanner screen
2. `NFC_FEATURE.md` - This documentation

### Modified Files
1. `lib/features/dashboard/presentation/dashboard_screen.dart` - Added NFC navigation
2. `pubspec.yaml` - Added nfc_manager dependency

## Key Differences: Web vs Mobile

### வித்தியாசம் (Difference):

| Feature | Web Route | NFC Route |
|---------|-----------|-----------|
| **Where it loads** | WebView-ல load ஆகும் | Mobile app screen-ல open ஆகும் |
| **Data display** | Website-ல காட்டும் | App-லேயே decode & display |
| **Navigation** | URL change ஆகும் | New screen push ஆகும் |
| **Back button** | WebView history | App navigation stack |

## Benefits

1. ✅ **Native Performance** - Faster than web-based NFC
2. ✅ **Better UX** - Full control over UI/UX
3. ✅ **Offline Capable** - Works without internet
4. ✅ **Secure** - Data stays in app, not sent to web
5. ✅ **Platform Integration** - Uses native NFC hardware

## Future Enhancements

1. **Write NFC Tags** - Not just read, but also write
2. **Multiple Tag Types** - Support Mifare, ISO, etc.
3. **History** - Save scanned NFC data
4. **Share** - Share decoded data
5. **QR Fallback** - QR code scanning if no NFC

## சுருக்கம் (Summary)

- **4 tabs** → WebView-ல website load ஆகும்
- **NFC tab (5th)** → Mobile app-லேயே NFC scan & decode screen
- Data **web-க்கு போகாது**, mobile app-லேயே display
- User-friendly interface with clear feedback
- Supports JSON, text, and URL formats

---

**எளிமையான விளக்கம்:**

Bottom bar-ல 5 icons இருக்கும்:
1. 🏠 Home → Website
2. 📅 Booking → Website
3. 💳 Payment → Website
4. 📜 History → Website
5. 📡 **NFC → Mobile app screen** ✨ **(NEW!)**

NFC click பண்ணா → Special screen opens → Scan பண்ணலாம் → Data mobile app-லேயே decode & show!
