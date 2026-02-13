# Captain Rider App - How It Works

## ✅ Profile Page
**Location**: `captain_rider_app/lib/screens/profile_screen.dart`

The profile page automatically displays all registered captain details:
- **Personal Info**: Name, Phone, DOB, Gender, Blood Group, Addresses
- **License Details**: License Number (for drivers)
- **Vehicle Fleet**: All registered vehicles with model, plate number, status
- **Earnings Summary**: Wallet Balance, Total Earnings, Total Trips, Rating
- **Quick Actions**: QR Code, Trip History, Earnings & Payouts

The profile refreshes automatically when opened and can be manually refreshed by pulling down.

---

## ✅ Location-Based Ride Matching (5km Radius)

### How It Works:
1. **Captain Goes Online**: When you toggle "Go Online" in the home screen
2. **Location Tracking**: App gets your current GPS location every 5 seconds
3. **Location Sync**: Your location is sent to the backend server
4. **Ride Search**: Backend searches for rides within **5km** of your location
5. **Vehicle Type Filter**: Only shows rides matching your vehicle type (Car/Auto/Bike)
6. **Ride Notification**: If a matching ride is found, you get a popup request

### Technical Details:

**Frontend** (`captain_rider_app/lib/services/api_service.dart`):
```dart
// Fetches rides within 5km radius
getPendingRides(lat: yourLat, lon: yourLon, vehicleType: 'Car')
```

**Backend** (`admin-backend/controllers/rideController.js`):
```javascript
// MongoDB geospatial query
pickupLocation: {
  $near: {
    $geometry: { type: 'Point', coordinates: [lon, lat] },
    $maxDistance: 5000  // 5km in meters
  }
}
```

### Ride Filtering Logic:
✅ Status must be `'requested'`
✅ No captain assigned yet (`captain: null`)
✅ Vehicle type must match (Car = Cab, Auto, Bike)
✅ Pickup location within 5km of your current location

---

## ✅ No Dummy Data

The system **only shows real rides** from the database. There is no dummy/fake data.

- If you don't see any rides, it means:
  1. No riders have requested rides in your area (5km radius)
  2. All nearby rides have already been accepted by other captains
  3. The rides don't match your vehicle type

To test the system:
1. Use the **Rider App** to create a real ride request
2. Make sure the pickup location is within 5km of the captain's location
3. Ensure the vehicle type matches (e.g., both set to "Car")

---

## 🔄 Real-Time Flow

### When a Rider Requests a Ride:
1. Rider selects pickup/dropoff and vehicle type (Car/Auto/Bike)
2. Ride is created in database with status `'requested'`
3. Ride's pickup location is stored as GeoJSON coordinates

### When Captain is Online:
1. Every 5 seconds, captain's app:
   - Gets current GPS location
   - Sends location to backend
   - Queries for nearby rides (5km radius)
   - Filters by vehicle type
2. If matching ride found → Shows popup notification
3. Captain can Accept or Reject
4. If accepted → Ride status changes to `'accepted'` and captain is assigned

---

## 📍 Location Requirements

### For Captains:
- Must grant location permissions to the app
- Must have GPS/Location services enabled
- Location updates every 5 seconds when online

### For Rides to Appear:
- Rider's pickup location must be within **5km** of captain's current location
- Vehicle type must match captain's registered type
- Ride must be in `'requested'` status (not already accepted)

---

## 🚗 Vehicle Type Matching

The system automatically matches:
- **Car** ↔ **Cab** (treated as same)
- **Auto** ↔ **Auto**
- **Bike** ↔ **Bike**

Your vehicle type is determined by:
- **Acting Driver**: The `serviceType` you selected during registration
- **Own Vehicle Driver**: The type of your first registered vehicle
- **Rental Only**: Not applicable (you don't receive ride requests)

---

## 🔧 Troubleshooting

### "No rides showing up"
1. ✅ Check you're online (green status)
2. ✅ Verify location permissions are granted
3. ✅ Ensure GPS is enabled
4. ✅ Confirm your account status is `'active'` (not pending/rejected)
5. ✅ Check if there are any real ride requests in your area

### "Wrong vehicle type rides appearing"
- This should not happen anymore. The system filters by:
  - Backend: `vehicleType` query parameter
  - Frontend: Double-checks vehicle type match before showing popup

### "Profile not showing my details"
- Pull down to refresh the profile page
- Check your internet connection
- Verify you completed the registration process

---

## 📊 Database Schema

### Ride Document:
```javascript
{
  _id: ObjectId,
  rider: ObjectId (ref: Rider),
  captain: ObjectId (ref: Captain) | null,
  status: 'requested' | 'accepted' | 'on_trip' | 'completed',
  vehicleType: 'Car' | 'Auto' | 'Bike',
  pickupLocation: {
    type: 'Point',
    coordinates: [longitude, latitude],
    address: String
  },
  destinationLocation: { ... },
  fare: Number,
  otp: String,
  createdAt: Date
}
```

### Captain Document:
```javascript
{
  _id: ObjectId,
  name: String,
  phone: String,
  captainTypes: ['acting_driver' | 'rental_only' | 'acting_driver_self_vehicle'],
  serviceType: 'Car' | 'Auto' | 'Bike',  // For acting drivers
  vehicles: [{ type, model, plateNumber, ... }],  // For own vehicle drivers
  location: {
    type: 'Point',
    coordinates: [longitude, latitude]
  },
  status: 'pending' | 'active' | 'rejected',
  isOnline: Boolean,
  totalTrips: Number,
  totalEarnings: Number,
  rating: Number
}
```

---

## ✨ Summary

✅ **Profile Page**: Shows all your registered details automatically
✅ **5km Radius**: Only rides within 5km of your location appear
✅ **No Dummy Data**: System only shows real rides from database
✅ **Vehicle Type Matching**: Automatic filtering by your vehicle type
✅ **Real-Time Updates**: Location synced every 5 seconds when online
✅ **Geospatial Queries**: MongoDB's `$near` operator for efficient location search
