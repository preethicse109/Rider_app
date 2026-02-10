# Captain Rider App - Application Flow

This document details the user flow and architecture for the Captain (Driver) Rider App.

## 1. Authentication & Onboarding Flow
- **Splash Screen**: Checks if user is logged in.
  - If Logged In -> **Home Screen**
  - If Not Logged In -> **Login Screen**
- **Login Screen**: Phone Number Authentication (OTP).
- **Registration**: 
  - Basic Details: Name, Email, Phone.
  - Vehicle Details: Car Model, Number Plate, Color, Type (Bike, Auto, Car).
- **Document Upload**: Driver License, Vehicle Insurance, RC Book.
- **Verification Status**:
  - Pending: Show "Waiting for Approval" screen.
  - Approved: Navigate to **Home Screen**.
  - Rejected: Show reason and "Re-upload" option.

## 2. Main Home Screen Flow
- **Map View**: Shows driver's current location on Google Maps/Mapbox.
- **Online/Offline Toggle**: 
  - Review: "You are Offline". No requests received.
  - Online: "You are Online". Listening for ride requests.
- **Earnings Summary**: Small widget showing today's earnings and trips.

## 3. Ride Request Flow
- **Floating Request Notification**:
  - Displays: Pickup Location, Dropoff Location (approx), Estimated Fare, Distance.
  - Actions: **Accept** or **Reject** (with countdown timer).
- **Accept Ride**:
  - Updates UI to "On the way to Pickup".
  - Shows Rider details (Name, Rating) and "Call" button.
  - "Navigate" button to open Maps (Google/Waze) for Pickup.

## 4. Ride In-Progress Flow
- **Arrived at Pickup**:
  - Button: "Arrived". Notifies Rider.
  - Waiting Timer starts.
- **Start Ride**:
  - Verify Rider (OTP specific).
  - Slide to "Start Trip".
  - "Navigate" button updates to Dropoff location.
- **During Ride**:
  - Real-time tracking.
  - SOS / Safety button.

## 5. Ride Completion Flow
- **End Trip**: 
  - Slide to "End Trip" at dropoff.
- **Payment Collection**:
  - Calculates Final Fare.
  - Shows Payment Mode (Cash / Wallet).
  - Checks if payment received (if online).
  - Button: "Collect Cash" (if cash).
- **Rating**: Rate the Rider.
- **Return to Home**: Ready for next ride.

## 6. Sidebar / Profile Menu
- **Profile**: Edit details, view documents.
- **Earnings History**: Daily/Weekly breakdown.
- **Wallet**: Balance, Withdraw to Bank.
- **Settings**: App sounds, Navigation preference, Language.
- **Logout**.

## Recommended Directory Structure
- `lib/screens`: All UI screens (Login, Home, Ride, etc.)
- `lib/widgets`: Reusable components (Buttons, Cards, Dialogs).
- `lib/services`: API calls, Firebase, Location Service.
- `lib/models`: Data models (Driver, Ride, Request).
- `lib/providers`: State management (Provider/Riverpod/Bloc).
- `lib/utils`: Constants, Themes, Helpers.
