const { calculateFare, getShiftDetails } = require('./services/pricingService');

console.log("=== Pricing Service Test (with Shifts) ===\n");

// Test Cases
const testCases = [
    { type: 'Bike', km: 5, min: 15, wait: 0 },
    { type: 'Auto', km: 8, min: 25, wait: 2 },
    { type: 'Cab Mini', km: 12, min: 35, wait: 5 },
    { type: 'Cab Sedan', km: 25, min: 60, wait: 10 }
];

// Define Shifts for Testing
const shifts = [
    { name: 'Day', hour: 10 },           // 10 AM (Standard)
    { name: 'Evening (Peak)', hour: 19 },// 7 PM (Peak)
    { name: 'Night', hour: 1 }           // 1 AM (Night)
];

shifts.forEach(shift => {
    // Create a date for this shift
    const date = new Date();
    date.setHours(shift.hour, 0, 0, 0);

    const shiftInfo = getShiftDetails(date);
    console.log(`\n--------------------------------------------------`);
    console.log(`Testing Shift: ${shift.name} (Hour: ${shift.hour}:00)`);
    console.log(`Detected Logic: ${shiftInfo.shift} | Multiplier: ${shiftInfo.multiplier}x`);
    console.log(`--------------------------------------------------`);

    testCases.forEach(test => {
        try {
            // Calculate fare using the mocked date
            const result = calculateFare(test.type, test.km, test.min, test.wait, 1.0, date);

            console.log(`[${test.type}] ${test.km}km, ${test.min}min -> ₹${result.finalFare}`);
            // console.log(`   Breakdown: Base: ${result.breakdown.baseFare}, TimeCost: ${result.breakdown.timeCost}, DistCost: ${result.breakdown.distanceCost}, Multiplier: ${result.breakdown.timeMultiplier}`);
        } catch (error) {
            console.error(`Error for ${test.type}:`, error.message);
        }
    });
});
