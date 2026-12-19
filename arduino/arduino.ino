#include <TFT_eSPI.h>
#include "SR04.h"

const int TRIG_PIN = 27;
const int ECHO_PIN = 33;
const int JOY_X  = 13;
const int JOY_Y  = 15;
const int JOY_SW = 22;
const int POT    = 36;
const int BTN1   = 2;
const int BTN2   = 25;

int cx, cy;
int prevB1 = 0;
unsigned long lastBlink=0;
unsigned long blinkGap = 3000;
bool eyesClosed=false;

unsigned long surpriseStart = 0;
unsigned long nextSurprise = 8000;
bool surprised = false;

SR04 sr04 = SR04(ECHO_PIN, TRIG_PIN);
TFT_eSPI tft = TFT_eSPI();

//written with AI assistance
void drawEyes() {
  tft.fillRect(cx - 60, cy - 45, 120, 40, TFT_BLACK);
  if (eyesClosed) {
    tft.fillRect(cx - 50, cy - 26, 22, 4, TFT_WHITE);
    tft.fillRect(cx + 28, cy - 26, 22, 4, TFT_WHITE);
  } else if (surprised) {
    tft.fillCircle(cx - 39, cy - 25, 12, TFT_WHITE);
    tft.fillCircle(cx + 39, cy - 25, 12, TFT_WHITE);
  } else {
    tft.fillEllipse(cx - 39, cy - 25, 7, 13, TFT_WHITE);
    tft.fillEllipse(cx + 39, cy - 25, 7, 13, TFT_WHITE);
  }
}

void drawMouth() {
  tft.fillRect(cx - 55, cy, 110, 55, TFT_BLACK);
  if (surprised) {
    tft.fillCircle(cx, cy + 28, 15, TFT_WHITE);
    tft.fillCircle(cx, cy + 28, 9, TFT_BLACK);
  } else {
      for (int a = 40; a <= 140; a += 5) {
      float rad = a * PI / 180.0;
      tft.fillCircle(cx + 22 * cos(rad), cy + 10 + 14 * sin(rad), 3, TFT_WHITE);
    }
  }
}

void setup() {
  Serial.begin(115200);
  tft.init();
  tft.setRotation(2);
  tft.fillScreen(TFT_BLACK);

  cx = tft.width() / 2;
  cy = tft.height() / 2;
  drawEyes();
  drawMouth();

  pinMode(JOY_SW, INPUT_PULLUP);
  pinMode(BTN1, INPUT_PULLUP);
  pinMode(BTN2, INPUT_PULLUP);
}

void loop() {
  long dist = sr04.Distance();
  int jx  = analogRead(JOY_X);
  int jy  = analogRead(JOY_Y);
  int jsw = digitalRead(JOY_SW) == LOW;
  int b1  = digitalRead(BTN1) == LOW;
  int b2  = digitalRead(BTN2) == LOW;
  int pot = analogRead(POT);

  Serial.print(dist); Serial.print(',');
  Serial.print(jx);   Serial.print(',');
  Serial.print(jy);   Serial.print(',');
  Serial.print(jsw);  Serial.print(',');
  Serial.print(b1);   Serial.print(',');
  Serial.print(b2);   Serial.print(',');
  Serial.println(pot);

  unsigned long now = millis();

  //blink animation
  if (!eyesClosed && now - lastBlink > blinkGap) {
    eyesClosed = true;
    lastBlink = now;
    drawEyes();
  } else if (eyesClosed && now - lastBlink > 150) {
    eyesClosed = false;
    blinkGap = random(2000, 5000);
    drawEyes();
  }

  //surprise face
  if (b1 == 1 && prevB1 == 0) {
    surprised = true;
    surpriseStart = now;
    drawEyes();
    drawMouth();
  }
  prevB1 = b1;

  if (surprised && now - surpriseStart > 1200) {
    surprised = false;
    drawEyes();
    drawMouth();
  }

  delay(20);

}