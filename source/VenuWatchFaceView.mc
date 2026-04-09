import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.SensorHistory;
import Toybox.UserProfile;

//! Main watch face view that displays time and health metrics
class VenuWatchFaceView extends WatchUi.WatchFace {

    // Colors - Vibrant palette for AMOLED
    private const COLOR_BACKGROUND = 0x000000;      // Pure black (AMOLED friendly)
    private const COLOR_TIME = 0xFFFFFF;            // White for time
    private const COLOR_DATE = 0xB0B0B0;            // Light gray for date
    private const COLOR_HEART = 0xFF4757;           // Coral red for heart rate
    private const COLOR_STEPS = 0x2ED573;           // Green for steps
    private const COLOR_DISTANCE = 0x1E90FF;        // Dodger blue for distance
    private const COLOR_CALORIES = 0xFFA502;        // Orange for calories
    private const COLOR_BATTERY_BODY = 0x7B68EE;    // Medium slate blue for body battery
    private const COLOR_SLEEP = 0x9B59B6;           // Purple for sleep
    private const COLOR_BATTERY_DEVICE = 0x00D9FF;  // Cyan for device battery
    private const COLOR_ICON = 0xFFFFFF;            // White for icons
    private const COLOR_LABEL = 0x808080;           // Gray for labels
    
    // Screen dimensions (will be set in onLayout)
    private var _screenWidth as Number = 0;
    private var _screenHeight as Number = 0;
    private var _centerX as Number = 0;
    private var _centerY as Number = 0;

    //! Constructor
    function initialize() {
        WatchFace.initialize();
    }

    //! Called when the layout is loaded
    //! @param dc Device context
    function onLayout(dc as Dc) as Void {
        _screenWidth = dc.getWidth();
        _screenHeight = dc.getHeight();
        _centerX = _screenWidth / 2;
        _centerY = _screenHeight / 2;
    }

    //! Called when the watch face needs to be updated
    //! @param dc Device context
    function onUpdate(dc as Dc) as Void {
        // Clear the screen with black background
        dc.setColor(COLOR_BACKGROUND, COLOR_BACKGROUND);
        dc.clear();

        // Draw all elements
        drawDeviceBattery(dc);
        drawTime(dc);
        drawDate(dc);
        drawHealthMetrics(dc);
    }

    //! Draw the current time (centered, smaller font)
    //! @param dc Device context
    private function drawTime(dc as Dc) as Void {
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;
        var minutes = clockTime.min;
        var amPm = "";
        
        // Handle 12/24 hour format
        var settings = System.getDeviceSettings();
        if (!settings.is24Hour) {
            amPm = (hours >= 12) ? "PM" : "AM";
            if (hours > 12) {
                hours = hours - 12;
            } else if (hours == 0) {
                hours = 12;
            }
        }
        
        // Format time string
        var timeString = Lang.format("$1$:$2$", [
            hours.format("%02d"),
            minutes.format("%02d")
        ]);
        
        // Draw time left of center to make room for AM/PM
        dc.setColor(COLOR_TIME, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            _centerX - 18,
            _centerY,
            Graphics.FONT_NUMBER_MEDIUM,
            timeString,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
        
        // Draw AM/PM indicator as subscript (at bottom-right of time)
        if (!amPm.equals("")) {
            dc.setColor(COLOR_DATE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(
                _centerX + 72,
                _centerY + 16,
                Graphics.FONT_XTINY,
                amPm,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
            );
        }
    }

    //! Draw the date and day of week
    //! @param dc Device context
    private function drawDate(dc as Dc) as Void {
        var now = Time.now();
        var info = Gregorian.info(now, Time.FORMAT_SHORT);
        
        // Day of week names (day_of_week is 1=Sunday through 7=Saturday)
        var dayNames = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
        var monthNames = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
        
        var dayIndex = info.day_of_week - 1;
        if (dayIndex < 0 || dayIndex > 6) {
            dayIndex = 0;
        }
        var dayOfWeek = dayNames[dayIndex];
        
        var monthIndex = info.month - 1;
        if (monthIndex < 0 || monthIndex > 11) {
            monthIndex = 0;
        }
        var monthStr = monthNames[monthIndex];
        
        // Format: "SAT, DEC 20"
        var dateString = Lang.format("$1$, $2$ $3$", [
            dayOfWeek,
            monthStr,
            info.day
        ]);
        
        // Draw date below time in center (smaller font, more spacing)
        dc.setColor(COLOR_DATE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            _centerX,
            _centerY + 55,
            Graphics.FONT_XTINY,
            dateString,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    //! Draw device battery at top of screen
    //! @param dc Device context
    private function drawDeviceBattery(dc as Dc) as Void {
        var stats = System.getSystemStats();
        var battery = stats.battery.toNumber();
        
        // Color based on battery level - fluorescent green when good, orange when medium, red when low
        var batteryColor = 0x39FF14;  // Fluorescent/neon green when good (50%+)
        if (battery < 20) {
            batteryColor = COLOR_HEART; // Red when low
        } else if (battery < 50) {
            batteryColor = COLOR_CALORIES; // Orange when medium
        }
        
        // Draw battery icon at top center (above time) - more spacing from time
        var battX = _centerX - 38;
        var battY = _centerY - 75;
        var battWidth = 24;
        var battHeight = 13;
        
        // Battery outline
        dc.setColor(batteryColor, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRectangle(battX, battY, battWidth, battHeight);
        dc.setPenWidth(1);
        
        // Battery tip (positive terminal)
        dc.fillRectangle(battX + battWidth, battY + 3, 4, 7);
        
        // Battery fill based on percentage
        var fillWidth = ((battWidth - 4) * battery / 100).toNumber();
        if (fillWidth > 0) {
            dc.fillRectangle(battX + 2, battY + 2, fillWidth, battHeight - 4);
        }
        
        // Draw percentage text next to icon
        dc.drawText(
            _centerX + 22,
            _centerY - 69,
            Graphics.FONT_TINY,
            battery.toString() + "%",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    //! Draw all health metrics in a circular layout around the edge
    //! @param dc Device context
    private function drawHealthMetrics(dc as Dc) as Void {
        // Radius for the outer circle of metrics
        var radius = _screenWidth / 2 - 50;
        
        // 8 positions equidistant around the circle (360/8 = 45 degrees apart)
        // Starting at 270 degrees (12 o'clock position), going clockwise
        
        // Position 1: 12 o'clock (270°) - Heart Rate (red)
        drawHeartMetric(dc, 270.0, radius, getHeartRate(), COLOR_HEART);
        
        // Position 2: 1:30 (315°) - Steps (green)
        drawStepsMetric(dc, 315.0, radius, getSteps(), COLOR_STEPS);
        
        // Position 3: 3 o'clock (0°) - Distance (blue)
        drawDistanceMetric(dc, 0.0, radius, getDistance() + "km", COLOR_DISTANCE);
        
        // Position 4: 4:30 (45°) - Active Minutes (purple)
        drawActiveMinutesMetric(dc, 45.0, radius, getActiveMinutes(), COLOR_SLEEP);
        
        // Position 5: 6 o'clock (90°) - Stairs/Floors (cyan)
        drawFloorsMetric(dc, 90.0, radius, getFloors(), 0x00CED1);
        
        // Position 6: 7:30 (135°) - Stress (pink)
        drawStressMetric(dc, 135.0, radius, getStress(), 0xFF69B4);
        
        // Position 7: 9 o'clock (180°) - Calories (orange)
        drawCaloriesMetric(dc, 180.0, radius, getCalories(), COLOR_CALORIES);
        
        // Position 8: 10:30 (225°) - Body Battery (violet)
        drawBatteryMetric(dc, 225.0, radius, getBodyBattery() + "%", COLOR_BATTERY_BODY);
    }

    //! Get position from angle
    private function getPosition(angleDeg as Float, radius as Number) as Array<Number> {
        var angleRad = angleDeg * 3.14159 / 180.0;
        var x = _centerX + (radius * Math.cos(angleRad)).toNumber();
        var y = _centerY + (radius * Math.sin(angleRad)).toNumber();
        return [x, y];
    }

    //! Draw Steps metric with footprint icon
    private function drawStepsMetric(dc as Dc, angleDeg as Float, radius as Number, value as String, color as Number) as Void {
        var pos = getPosition(angleDeg, radius);
        var x = pos[0];
        var y = pos[1];
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Draw shoe/footprint shape (scaled up)
        dc.fillEllipse(x, y - 22, 6, 9);  // Main foot
        dc.fillCircle(x - 4, y - 32, 3);   // Toe 1
        dc.fillCircle(x + 1, y - 34, 3);   // Toe 2
        dc.fillCircle(x + 6, y - 31, 3);   // Toe 3
        
        dc.drawText(x, y + 16, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Draw Calories metric with fire icon
    private function drawCaloriesMetric(dc as Dc, angleDeg as Float, radius as Number, value as String, color as Number) as Void {
        var pos = getPosition(angleDeg, radius);
        var x = pos[0];
        var y = pos[1];
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Draw fire/flame shape - outer flame
        dc.fillPolygon([
            [x, y - 35],      // Top tip
            [x + 7, y - 24],  // Right upper curve
            [x + 10, y - 14], // Right side
            [x + 6, y - 9],   // Right bottom
            [x, y - 12],      // Bottom center dip
            [x - 6, y - 9],   // Left bottom
            [x - 10, y - 14], // Left side
            [x - 7, y - 24]   // Left upper curve
        ]);
        // Inner flame (yellow/lighter effect using background cut-out)
        dc.setColor(0xFFD700, Graphics.COLOR_TRANSPARENT);  // Gold/yellow inner
        dc.fillPolygon([
            [x, y - 28],      // Inner top
            [x + 4, y - 20],  // Inner right
            [x + 3, y - 12],  // Inner right bottom
            [x, y - 15],      // Inner bottom
            [x - 3, y - 12],  // Inner left bottom
            [x - 4, y - 20]   // Inner left
        ]);
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + 16, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Draw Floors metric with stairs icon
    private function drawFloorsMetric(dc as Dc, angleDeg as Float, radius as Number, value as String, color as Number) as Void {
        var pos = getPosition(angleDeg, radius);
        var x = pos[0];
        var y = pos[1];
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Draw stairs (4 steps going up)
        dc.fillRectangle(x - 10, y - 14, 5, 5);  // Step 1 (bottom)
        dc.fillRectangle(x - 5, y - 20, 5, 11);  // Step 2
        dc.fillRectangle(x, y - 26, 5, 17);      // Step 3
        dc.fillRectangle(x + 5, y - 32, 5, 23);  // Step 4 (top)
        
        dc.drawText(x, y + 16, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Draw Active Minutes metric with running person icon
    private function drawActiveMinutesMetric(dc as Dc, angleDeg as Float, radius as Number, value as String, color as Number) as Void {
        var pos = getPosition(angleDeg, radius);
        var x = pos[0];
        var y = pos[1];
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Draw running person icon (scaled up)
        dc.fillCircle(x, y - 32, 5);  // Head
        // Body (diagonal line suggesting motion)
        dc.setPenWidth(3);
        dc.drawLine(x, y - 27, x - 3, y - 17);  // Torso
        // Arms (spread out for running)
        dc.drawLine(x - 3, y - 23, x - 10, y - 26);  // Back arm
        dc.drawLine(x - 3, y - 23, x + 6, y - 20);  // Front arm
        // Legs (running stride)
        dc.drawLine(x - 3, y - 17, x - 10, y - 9);  // Back leg
        dc.drawLine(x - 3, y - 17, x + 5, y - 9);  // Front leg
        dc.setPenWidth(1);
        
        dc.drawText(x, y + 16, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Draw Body Battery metric with lightning bolt icon
    private function drawBatteryMetric(dc as Dc, angleDeg as Float, radius as Number, value as String, color as Number) as Void {
        var pos = getPosition(angleDeg, radius);
        var x = pos[0];
        var y = pos[1];
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Draw lightning bolt (scaled up)
        dc.fillPolygon([
            [x + 3, y - 35],   // Top
            [x - 3, y - 21],   // Middle left
            [x + 2, y - 21],   // Middle center
            [x - 5, y - 8],    // Bottom
            [x + 2, y - 18],   // Lower middle
            [x - 1, y - 18],   // Lower middle left
            [x + 6, y - 32]    // Upper right
        ]);
        
        dc.drawText(x, y + 16, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Draw Distance metric with location pin icon
    private function drawDistanceMetric(dc as Dc, angleDeg as Float, radius as Number, value as String, color as Number) as Void {
        var pos = getPosition(angleDeg, radius);
        var x = pos[0];
        var y = pos[1];
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Draw location pin (scaled up)
        dc.fillCircle(x, y - 27, 8);  // Top circle
        dc.fillPolygon([[x - 8, y - 24], [x + 8, y - 24], [x, y - 9]]);  // Triangle point
        dc.setColor(COLOR_BACKGROUND, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y - 27, 3);  // Inner hole
        
        // Reset color back for text!
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + 16, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Draw Heart Rate metric with heart icon
    private function drawHeartMetric(dc as Dc, angleDeg as Float, radius as Number, value as String, color as Number) as Void {
        var pos = getPosition(angleDeg, radius);
        var x = pos[0];
        var y = pos[1];
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Draw heart shape using two circles and a triangle (scaled up)
        dc.fillCircle(x - 6, y - 26, 7);
        dc.fillCircle(x + 6, y - 26, 7);
        dc.fillPolygon([[x - 12, y - 24], [x + 12, y - 24], [x, y - 9]]);
        
        dc.drawText(x, y + 16, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Draw Stress metric with brain/wave icon
    private function drawStressMetric(dc as Dc, angleDeg as Float, radius as Number, value as String, color as Number) as Void {
        var pos = getPosition(angleDeg, radius);
        var x = pos[0];
        var y = pos[1];
        
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // Draw stress wave/zigzag icon (scaled up)
        dc.setPenWidth(3);
        dc.drawLine(x - 12, y - 18, x - 6, y - 30);
        dc.drawLine(x - 6, y - 30, x, y - 14);
        dc.drawLine(x, y - 14, x + 6, y - 30);
        dc.drawLine(x + 6, y - 30, x + 12, y - 18);
        dc.setPenWidth(1);
        
        dc.drawText(x, y + 16, Graphics.FONT_TINY, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Get current heart rate
    //! @return Heart rate as string
    private function getHeartRate() as String {
        try {
            // Try to get current heart rate from activity info
            if (Activity has :getActivityInfo) {
                var activityInfo = Activity.getActivityInfo();
                if (activityInfo != null && activityInfo has :currentHeartRate && activityInfo.currentHeartRate != null) {
                    return activityInfo.currentHeartRate.toString();
                }
            }
            
            // Try to get from sensor history if no current reading
            if (Toybox has :SensorHistory && SensorHistory has :getHeartRateHistory) {
                var hrIterator = SensorHistory.getHeartRateHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
                if (hrIterator != null) {
                    var sample = hrIterator.next();
                    if (sample != null && sample has :heartRate && sample.heartRate != null && sample.heartRate > 0 && sample.heartRate < 255) {
                        return sample.heartRate.toString();
                    }
                }
            }
        } catch (ex) {
            // Silently handle any errors
        }
        
        return "--";
    }

    //! Get steps count for today
    //! @return Steps as formatted string
    private function getSteps() as String {
        var info = ActivityMonitor.getInfo();
        if (info != null && info.steps != null) {
            var steps = info.steps;
            if (steps >= 10000) {
                return (steps / 1000.0).format("%.1f") + "k";
            }
            return steps.toString();
        }
        return "--";
    }

    //! Get distance walked in kilometers
    //! Tries native Garmin distance first, falls back to steps-based calculation
    //! @return Distance as formatted string
    private function getDistance() as String {
        var info = ActivityMonitor.getInfo();
        if (info != null) {
            // Try native distance field first (stored in cm)
            if (info.distance != null && info.distance > 0) {
                var distanceCm = info.distance;
                var km = distanceCm / 100000;
                var decimalPart = (distanceCm % 100000) / 10000;
                return km.toString() + "." + decimalPart.toString();
            }
            
            // Fallback: calculate from steps (avg stride ~0.75m)
            if (info.steps != null && info.steps > 0) {
                var meters = (info.steps * 3) / 4;  // steps * 0.75
                var km = meters / 1000;
                var decimalPart = (meters % 1000) / 100;
                return km.toString() + "." + decimalPart.toString();
            }
        }
        return "0.0";
    }

    //! Get calories burned today
    //! @return Calories as formatted string
    private function getCalories() as String {
        var info = ActivityMonitor.getInfo();
        if (info != null && info.calories != null) {
            return info.calories.toString();
        }
        return "--";
    }

    //! Get floors/stairs climbed today
    //! @return Floors as string
    private function getFloors() as String {
        var info = ActivityMonitor.getInfo();
        if (info != null && info has :floorsClimbed && info.floorsClimbed != null) {
            return info.floorsClimbed.toString();
        }
        return "--";
    }

    //! Get body battery percentage
    //! @return Body battery as string
    private function getBodyBattery() as String {
        try {
            if (Toybox has :SensorHistory && SensorHistory has :getBodyBatteryHistory) {
                var bbIterator = SensorHistory.getBodyBatteryHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
                if (bbIterator != null) {
                    var sample = bbIterator.next();
                    if (sample != null && sample has :data && sample.data != null) {
                        return sample.data.toNumber().toString();
                    }
                }
            }
        } catch (ex) {
            // Silently handle any errors
        }
        return "--";
    }

    //! Get current stress level (Note: Garmin measures stress periodically, not real-time)
    //! @return Stress level as string (0-100)
    private function getStress() as String {
        try {
            // Get stress from SensorHistory (most reliable source)
            // Stress is measured periodically by Garmin, not continuously like HR
            if (Toybox has :SensorHistory && SensorHistory has :getStressHistory) {
                // Look back up to 30 minutes to find the most recent reading
                var stressIterator = SensorHistory.getStressHistory({:period => 1800, :order => SensorHistory.ORDER_NEWEST_FIRST});
                if (stressIterator != null) {
                    var sample = stressIterator.next();
                    // Loop through samples to find valid reading
                    while (sample != null) {
                        if (sample has :data && sample.data != null) {
                            var stressVal = sample.data;
                            if (stressVal != null) {
                                var val = stressVal.toNumber();
                                // Valid stress range is 0-100, -1 or -2 means invalid/measuring
                                if (val >= 0 && val <= 100) {
                                    return val.toString();
                                }
                            }
                        }
                        sample = stressIterator.next();
                    }
                }
            }
        } catch (ex) {
            // Silently handle any errors
        }
        return "--";
    }

    //! Get active minutes for today
    //! @return Active minutes as string with "m" suffix
    private function getActiveMinutes() as String {
        try {
            var info = ActivityMonitor.getInfo();
            if (info != null) {
                // Try activeMinutesDay (moderate + vigorous)
                var activeMinutes = info.activeMinutesDay;
                if (activeMinutes != null) {
                    var total = 0;
                    // activeMinutesDay contains moderate and vigorous
                    if (activeMinutes has :moderate && activeMinutes.moderate != null) {
                        total += activeMinutes.moderate;
                    }
                    if (activeMinutes has :vigorous && activeMinutes.vigorous != null) {
                        total += activeMinutes.vigorous;
                    }
                    return total.toString() + "m";
                }
            }
        } catch (ex) {
            // Silently handle any errors
        }
        return "0m";
    }

    //! Called when entering sleep mode
    function onEnterSleep() as Void {
        WatchUi.requestUpdate();
    }

    //! Called when exiting sleep mode
    function onExitSleep() as Void {
        WatchUi.requestUpdate();
    }
}

