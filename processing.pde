import processing.serial.*;

// =====================
// DATA STRUCTURES
// =====================

class RadarDot {
  float angle;    // Angle in degrees
  float distance; // Distance in cm
  boolean isULS1; // True if belongs to ULS1, false if belongs to ULS2
  
  RadarDot(float angle, float distance, boolean isULS1) {
    this.angle = angle;
    this.distance = distance;
    this.isULS1 = isULS1;
  }
}

Serial myPort;

// Store a history of dots for each sensor
ArrayList<RadarDot> dots = new ArrayList<RadarDot>();

// Adjust as needed
float radarRadius = 200;    // pixels
float detectionThreshold = 10;  // cm
float cmToPixelScale = 1.0; // 1 cm = 1 pixel (adjust if you want)

// Current servo angle from Arduino (0..180)
float servoAngle = 0;

// Current distances for each sensor
float uls1Distance = 0;
float uls2Distance = 0;

// If you want to limit how many dots are stored, define a maximum
int maxDots = 200; // or -1 for unlimited

void setup() {
  size(600, 600);
  
  // List available ports for debugging
  println(Serial.list());
  // Select the correct port index for your Arduino
  String portName = Serial.list()[0];
  myPort = new Serial(this, portName, 9600);
  myPort.bufferUntil('\n');
  
  textAlign(CENTER);
  textSize(14);
}

void draw() {
  background(0);
  
  // Translate origin to center
  translate(width/2, height/2);
  
  // 1) Draw the radar circle
  stroke(255);
  noFill();
  ellipse(0, 0, 2*radarRadius, 2*radarRadius);
  
  // 2) Draw the horizontal green line (divider)
  stroke(0, 255, 0);
  line(-radarRadius, 0, radarRadius, 0);
  
  // Label top half as "ULS2", bottom half as "ULS1"
  fill(150, 75, 0);  // some light brown color for text
  noStroke();
  text("ULS2", 0, -radarRadius/2);
  text("ULS1", 0, radarRadius/2 + 15);
  
  // 3) Draw all stored dots
  for (RadarDot dot : dots) {
    drawSensorDot(dot);
  }
  
  // 4) Display current values at the top
  fill(255);
  text("Servo Angle: " + servoAngle, 0, -radarRadius - 20);
  text("ULS1 Dist: " + uls1Distance + " cm", 0, -radarRadius - 40);
  text("ULS2 Dist: " + uls2Distance + " cm", 0, -radarRadius - 60);
}

// ----------------------------------------
// Draw a single dot for a stored reading
// ----------------------------------------
void drawSensorDot(RadarDot d) {
  // Convert angle to radians
  float rad = radians(d.angle);
  
  // Convert distance from cm to pixels
  float distPx = d.distance * cmToPixelScale;
  
  // Clamp distance so we don't go beyond circle
  if (distPx > radarRadius) distPx = radarRadius;
  
  // If distance is within detection threshold => color red
  // Otherwise, color white (or skip if you want)
  if (d.distance <= detectionThreshold && d.distance > 0) {
    fill(255, 0, 0);
  } else {
    fill(255);
  }
  noStroke();
  
  // Place dot at (distPx*cos(rad), distPx*sin(rad))
  ellipse(distPx * cos(rad), distPx * sin(rad), 8, 8);
}

// ----------------------------------------
// Parse Arduino data in serialEvent
// ----------------------------------------
void serialEvent(Serial myPort) {
  String inData = myPort.readStringUntil('\n');
  if (inData != null) {
    inData = trim(inData);
    println("Raw: " + inData); // debug
    
    // Example format: "Angle: 90 | ULS1 Distance: 50 cm | ULS2 Distance: 30 cm"
    if (inData.indexOf("Angle:") != -1) {
      String[] dataParts = split(inData, "|");
      if (dataParts.length >= 3) {
        // Parse servo angle
        String[] angleParts = split(dataParts[0], ":");
        if (angleParts.length == 2) {
          servoAngle = float(trim(angleParts[1]));
          // Ensure angle is in 0..180
          servoAngle = constrain(servoAngle, 0, 180);
        }
        
        // Parse ULS1
        String[] uls1Parts = split(dataParts[1], ":");
        if (uls1Parts.length == 2) {
          String val = trim(uls1Parts[1]);  // e.g. "50 cm"
          val = val.replace("cm", "");
          uls1Distance = float(trim(val));
        }
        
        // Parse ULS2
        String[] uls2Parts = split(dataParts[2], ":");
        if (uls2Parts.length == 2) {
          String val = trim(uls2Parts[1]);  // e.g. "30 cm"
          val = val.replace("cm", "");
          uls2Distance = float(trim(val));
        }
        
        // Now we map angles:
        // - ULS1 is shown on bottom half (180..360)
        // - ULS2 is shown on top half (0..180)
        float angleULS1 = map(servoAngle, 0, 180, 180, 360);
        float angleULS2 = map(servoAngle, 0, 180, 0, 180);
        
        // Create a new dot for each sensor reading
        // If distance > 0, we add it to the list
        if (uls1Distance > 0) {
          dots.add(new RadarDot(angleULS1, uls1Distance, true));
        }
        if (uls2Distance > 0) {
          dots.add(new RadarDot(angleULS2, uls2Distance, false));
        }
        
        // Optional: limit the array size so we don't store too many dots
        while (maxDots > 0 && dots.size() > maxDots) {
          dots.remove(0); // remove the oldest dot
        }
      }
    }
  }
}
