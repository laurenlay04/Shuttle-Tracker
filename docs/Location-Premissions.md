# Configuring Location Permissions in Xcode

## Add "When In Use" permission

1. Open `Info.plist` in the Project Navigator
2. Hover over an existing row and click the **+** button
3. Type `NSLocationWhenInUseUsageDescription` and press Enter
4. Set the value to a short description of why the app needs location (e.g. `We need your location to find nearby bus stops`)

## Add "Always" permission

1. In `Info.plist`, hover over an existing row and click the **+** button
2. Type `NSLocationAlwaysAndWhenInUseUsageDescription` and press Enter
3. Set the value to a short description (e.g. `We use your location in the background to alert you about upcoming stops`)

## Enable Background Location capability (required for "Always")

1. Click the project file at the top of the Project Navigator
2. Select your app target, then go to the **Signing & Capabilities** tab
3. Click **+ Capability** and add **Background Modes**
4. Check **Location updates**