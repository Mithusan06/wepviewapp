# Timeout & Inactivity Handling

## Overview
Enhanced the dashboard screen to handle slow loading times, timeouts, and inactivity periods with better user feedback and automatic retry mechanisms.

## Features Implemented

### 1. **Loading Timeout** ⏱️
- **Timeout Duration**: 30 seconds
- **Behavior**: If a page takes longer than 30 seconds to load, it automatically times out
- **User Feedback**: Shows warning SnackBar with retry option
- **Auto-Cancel**: Timer is automatically canceled when page loads successfully

### 2. **Inactivity Detection** 💤
- **Threshold**: 5 minutes of inactivity
- **Detection**: Tracks last activity time on every page load
- **Warning**: Shows informative message when navigating after long inactivity
- **User Experience**: Warns users that loading may take longer due to inactivity

### 3. **Error States** ❌
- **Network Errors**: Catches WebView resource errors
- **Timeout Errors**: Handles loading timeouts gracefully
- **User-Friendly UI**: Shows clear error screen with retry button
- **Error Messages**: Displays specific error descriptions when available

### 4. **Retry Mechanism** 🔄
- **Manual Retry**: Large retry button on error screen
- **Quick Retry**: SnackBar action button for timeout
- **State Reset**: Clears error state before retrying
- **Same Page**: Retries loading the current page/route

## Implementation Details

### State Variables
```dart
bool _hasError = false;           // Error state flag
String _errorMessage = '';        // Error description
DateTime? _lastActivityTime;      // Last user activity timestamp
Timer? _loadingTimeout;           // Loading timeout timer
```

### Timeout Configuration
```dart
static const Duration timeoutDuration = Duration(seconds: 30);
```

### Inactivity Configuration
```dart
// Checks if inactive for more than 5 minutes
if (inactiveDuration.inMinutes > 5) {
  _showInactivityWarning(index);
}
```

## User Experience Flow

### Normal Navigation
```
User taps tab → Page starts loading → Timer starts → Page loads → Timer canceled ✅
```

### Timeout Scenario
```
User taps tab → Page starts loading → 30 seconds pass → Timeout triggered
→ Show warning SnackBar with Retry button → User can retry
```

### Inactivity Scenario
```
User inactive for 5+ minutes → Taps navigation → Shows warning message
→ "Loading may take longer due to inactivity..." → Continues with navigation
```

### Error Scenario
```
Navigation request → Network error/Resource error → Show error screen
→ Display error icon and message → Show Retry button → User can retry
```

## UI Components

### Loading Screen
- Spinner with brand color
- "Loading..." text
- "This may take a moment" subtitle
- Covers entire screen with white background

### Error Screen
- Cloud-off icon (80px)
- "Unable to Load" title
- Error message or generic connection message
- Large "Retry" button with refresh icon

### SnackBars

#### Timeout SnackBar
- **Color**: Orange (warning)
- **Icon**: Warning amber icon
- **Message**: "Loading is taking longer than usual. Tap retry to reload."
- **Action**: Retry button
- **Duration**: 5 seconds

#### Inactivity SnackBar
- **Color**: Brand blue
- **Icon**: Info outline icon
- **Message**: "Loading may take longer due to inactivity..."
- **Duration**: 2 seconds
- **Auto-dismiss**: Proceeds with navigation after 500ms

## Code Structure

### Timeout Management
```dart
void _startLoadingTimeout() {
  _cancelLoadingTimeout();
  _loadingTimeout = Timer(timeoutDuration, () {
    // Handle timeout
  });
}

void _cancelLoadingTimeout() {
  _loadingTimeout?.cancel();
  _loadingTimeout = null;
}
```

### Navigation with Inactivity Check
```dart
void _navigateToRoute(int index) {
  // Check for inactivity (5+ minutes)
  if (_lastActivityTime != null) {
    final inactiveDuration = DateTime.now().difference(_lastActivityTime!);
    if (inactiveDuration.inMinutes > 5) {
      _showInactivityWarning(index);
      return;
    }
  }

  // Proceed with navigation
  _webViewController.loadRequest(Uri.parse('$baseUrl${route.path}'));
  _lastActivityTime = DateTime.now();
}
```

### Retry Logic
```dart
void _retryCurrentPage() {
  setState(() {
    _hasError = false;
  });
  final route = _routes[_currentIndex];
  _webViewController.loadRequest(Uri.parse('$baseUrl${route.path}'));
}
```

## Benefits

1. ✅ **Better UX**: Users know what's happening during slow loads
2. ✅ **Clear Feedback**: Visual indicators for loading, errors, and timeouts
3. ✅ **Easy Recovery**: One-tap retry on errors
4. ✅ **Inactivity Awareness**: Warns users about potential delays
5. ✅ **Resource Management**: Timers are properly canceled to prevent memory leaks
6. ✅ **Error Transparency**: Shows actual error messages when available

## Testing

### Test Timeout
1. Disable internet
2. Tap any navigation tab
3. Wait 30 seconds
4. Verify timeout SnackBar appears
5. Tap "Retry" to reload

### Test Inactivity
1. Leave app idle for 5+ minutes
2. Tap any navigation tab
3. Verify inactivity warning appears
4. Verify page loads normally

### Test Error State
1. Disconnect from internet
2. Tap navigation immediately
3. Verify error screen shows
4. Tap "Retry" button
5. Reconnect internet
6. Verify page loads successfully

### Test Normal Flow
1. Tap navigation tabs
2. Verify pages load normally
3. Verify loading indicator shows briefly
4. Verify no timeout/error messages

## Configuration

### Adjust Timeout Duration
```dart
static const Duration timeoutDuration = Duration(seconds: 30); // Change this
```

### Adjust Inactivity Threshold
```dart
if (inactiveDuration.inMinutes > 5) { // Change 5 to desired minutes
  _showInactivityWarning(index);
}
```

## Memory Management

- **Timer Disposal**: Timeout timer is properly canceled in `dispose()`
- **Mounted Checks**: All UI updates check `mounted` state
- **State Cleanup**: Error states are cleared before retrying

## Future Enhancements (Optional)

1. **Progressive Timeout**: Show progress during long loads
2. **Offline Mode**: Cache pages for offline viewing
3. **Connectivity Check**: Detect network changes proactively
4. **Custom Error Pages**: Different UI for different error types
5. **Analytics**: Track timeout/error rates
6. **Smart Retry**: Exponential backoff on repeated failures
