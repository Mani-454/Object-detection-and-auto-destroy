// Include necessary libraries
#include <Servo.h>
#include <NewPing.h>

// Define pins for ultrasonic sensors
#define TRIGGER_PIN_ULS1 6
#define ECHO_PIN_ULS1 7
#define TRIGGER_PIN_ULS2 5
#define ECHO_PIN_ULS2 4

// Define pins for LEDs
#define LED_PIN1 8
#define LED_PIN2 9

// Define servo pin
#define SERVO_PIN 2

// Maximum distance to check for object detection (in centimeters)
#define MAX_DISTANCE 200
#define DETECTION_THRESHOLD 10 // Object detected if within 50 cm

// Create NewPing objects for ultrasonic sensors
NewPing sonarULS1(TRIGGER_PIN_ULS1, ECHO_PIN_ULS1, MAX_DISTANCE);
NewPing sonarULS2(TRIGGER_PIN_ULS2, ECHO_PIN_ULS2, MAX_DISTANCE);

// Create Servo object
Servo servoMotor;

// Variables for servo movement
int angle = 0;           // Current angle of the servo
int step = 1;            // Step size for servo movement

void setup() {
  Serial.begin(9600);       // Initialize serial communication

  servoMotor.attach(SERVO_PIN); // Attach the servo to the pin
  servoMotor.write(angle);      // Move servo to initial position

  pinMode(LED_PIN1, OUTPUT); // Set LED1 as output
  pinMode(LED_PIN2, OUTPUT); // Set LED2 as output

  digitalWrite(LED_PIN1, LOW); // Turn off LED1
  digitalWrite(LED_PIN2, LOW); // Turn off LED2
}

void loop() {
  // Move servo
  servoMotor.write(angle);

  // Read distances from ultrasonic sensors
  unsigned int distanceULS1 = sonarULS1.ping_cm();
  unsigned int distanceULS2 = sonarULS2.ping_cm();

  // Debugging: Print distances to Serial Monitor
  Serial.print("Angle: ");
  Serial.print(angle);
  Serial.print(" | ULS1 Distance: ");
  Serial.print(distanceULS1);
  Serial.print(" cm | ULS2 Distance: ");
  Serial.print(distanceULS2);
  Serial.println(" cm");

  // Check ULS1 for object detection
  if (distanceULS1 > 0 && distanceULS1 <= DETECTION_THRESHOLD) {
    digitalWrite(LED_PIN1, HIGH); // Turn on LED1
    Serial.println("Object detected by ULS1. Servo stopped.");
    while (distanceULS1 > 0 && distanceULS1 <= DETECTION_THRESHOLD) {
      // Continuously check until object is cleared
      distanceULS1 = sonarULS1.ping_cm();
      delay(100);
    }
    digitalWrite(LED_PIN1, LOW); // Turn off LED1
    Serial.println("Object cleared from ULS1. Resuming servo movement.");
  }

  // Check ULS2 for object detection
  if (distanceULS2 > 0 && distanceULS2 <= DETECTION_THRESHOLD) {
    digitalWrite(LED_PIN2, HIGH); // Turn on LED2
    Serial.println("Object detected by ULS2. Servo stopped.");
    while (distanceULS2 > 0 && distanceULS2 <= DETECTION_THRESHOLD) {
      // Continuously check until object is cleared
      distanceULS2 = sonarULS2.ping_cm();
      delay(100);
    }
    digitalWrite(LED_PIN2, LOW); // Turn off LED2
    Serial.println("Object cleared from ULS2. Resuming servo movement.");
  }

  // Increment angle
  angle += step;
  // Reverse direction at ends
  if (angle >= 180 || angle <= 0) {
    step = -step;
  }

  delay(20); // Small delay for servo to move
}
