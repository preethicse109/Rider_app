/**
 * Pricing Service for Rider App
 * Handles fare calculation logic similar to Uber/Ola/Rapido.
 * Includes: Wait time, Surge, Shift timings, Base Fares, Per Km/Min charges, Platform Fee, GST.
 */

const PRICING_CONFIG = {
    Bike: {
        baseFare: 30,           // Base fare in currency units
        baseDistanceKm: 2,      // Distance included in base fare
        perKmRate: 8,           // Cost per additional km
        perMinuteRate: 1,       // Cost per minute of trip time
        waitingChargePerMin: 1, // Waiting cost per minute
        minimumFare: 30         // Minimum fare regardless of distance
    },
    Auto: {
        baseFare: 45,
        baseDistanceKm: 2,
        perKmRate: 15,
        perMinuteRate: 2,
        waitingChargePerMin: 2,
        minimumFare: 50
    },
    'Cab Mini': { // Examples: Hatchback, basic sedan
        baseFare: 70,
        baseDistanceKm: 3,
        perKmRate: 18,
        perMinuteRate: 2.5,
        waitingChargePerMin: 3,
        minimumFare: 80
    },
    'Cab Sedan': { // Examples: Premium sedan, SUV
        baseFare: 100,
        baseDistanceKm: 4,
        perKmRate: 22,
        perMinuteRate: 3.5,
        waitingChargePerMin: 5,
        minimumFare: 120
    }
};

const PLATFORM_FEE = 10; // Fixed platform fee (can be percentage as well)
const GST_PERCENTAGE = 5; // 5% GST

/**
 * Determine the current shift details and multiplier.
 * Timings:
 * - Day: 06:00 - 18:00 (Multiplier: 1.0)
 * - Evening (Peak): 18:00 - 23:00 (Multiplier: 1.5)
 * - Night: 23:00 - 06:00 (Multiplier: 1.8)
 */
function getShiftDetails(date = new Date()) {
    const hours = date.getHours();

    // Night Shift: 11 PM to 6 AM (23:00 - 06:00)
    if (hours >= 23 || hours < 6) {
        return { shift: 'Night', multiplier: 1.8 };
    }

    // Evening Shift (Peak): 6 PM to 11 PM (18:00 - 23:00)
    if (hours >= 18 && hours < 23) {
        return { shift: 'Evening (Peak)', multiplier: 1.5 };
    }

    // Day Shift: 6 AM to 6 PM (06:00 - 18:00)
    return { shift: 'Day', multiplier: 1.0 };
}

function getTimeMultiplier(date) {
    return getShiftDetails(date).multiplier;
}

/**
 * Calculate the estimated fare for a ride.
 * @param {string} vehicleType - Type of vehicle (Bike, Auto, Cab Mini, Cab Sedan)
 * @param {number} distanceKm - Estimated distance in KM
 * @param {number} durationMin - Estimated duration in Minutes
 * @param {number} waitingTimeMin - Waiting time in Minutes (default 0)
 * @param {number} surgeMultiplier - Dynamic surge multiplier (default 1.0)
 * @param {Date} bookingDate - Date of the ride (default new Date())
 * @returns {Object} - Breakdown of the fare calculation
 */
function calculateFare(vehicleType, distanceKm, durationMin, waitingTimeMin = 0, surgeMultiplier = 1.0, bookingDate = new Date()) {
    const config = PRICING_CONFIG[vehicleType];

    if (!config) {
        throw new Error(`Invalid vehicle type: ${vehicleType}`);
    }

    // 1. Calculate Base Component
    let distanceCost = 0;
    if (distanceKm > config.baseDistanceKm) {
        distanceCost = (distanceKm - config.baseDistanceKm) * config.perKmRate;
    }

    const timeCost = durationMin * config.perMinuteRate;
    const waitingCost = waitingTimeMin * config.waitingChargePerMin;

    // Initial Subtotal (Base + Distance + Time + Waiting)
    // Note: Base Fare covers the first X kms, but typically we add base fare TO the extra distance cost.
    // Different models exist. Here: Base Fare + (Extra Distance * Rate) + Time Charges.
    let baseTotal = config.baseFare + distanceCost + timeCost + waitingCost;

    // 2. Apply Time Multiplier (Shift Logic)
    const timeMultiplier = getTimeMultiplier(bookingDate);
    let timeAdjustedTotal = baseTotal * timeMultiplier;

    // 3. Apply Surge Pricing
    let surgeTotal = timeAdjustedTotal * surgeMultiplier;

    // 4. Ensure Minimum Fare
    if (surgeTotal < config.minimumFare) {
        surgeTotal = config.minimumFare;
    }

    // 5. Add Platform Fee
    let totalWithPlatformFee = surgeTotal + PLATFORM_FEE;

    // 6. Calculate GST
    const gstAmount = (totalWithPlatformFee * GST_PERCENTAGE) / 100;

    // 7. Final Total
    const finalTotal = totalWithPlatformFee + gstAmount;

    return {
        vehicleType,
        breakdown: {
            baseFare: config.baseFare,
            distanceCost: parseFloat(distanceCost.toFixed(2)),
            timeCost: parseFloat(timeCost.toFixed(2)),
            waitingCost: parseFloat(waitingCost.toFixed(2)),
            subtotal: parseFloat(baseTotal.toFixed(2)),
            timeMultiplier,
            surgeMultiplier,
            platformFee: PLATFORM_FEE,
            gst: parseFloat(gstAmount.toFixed(2)),
            totalBeforeRound: parseFloat(finalTotal.toFixed(2))
        },
        finalFare: Math.round(finalTotal) // Round to nearest integer
    };
}

module.exports = {
    calculateFare,
    getTimeMultiplier,
    getShiftDetails,
    PRICING_CONFIG
};
