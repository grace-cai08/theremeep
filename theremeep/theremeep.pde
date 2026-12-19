import ddf.minim.*;
import ddf.minim.ugens.*;
import processing.serial.*;

//input vars
Serial port;
int dist, joyX, joyY, joySW, btn1, btn2, pot; //inputs

//minim vars
Minim minim;
AudioOutput out;
MoogFilter moog;
Delay delay;
Oscil wave;
Summer mix;

//value vars
int prevBtn1 = 0;
int prevBtn2 = 0;
int joystickCenter = 1860;
int deadband = 300; //ignore accidental nudges to joystick
int pot_max = 4095;
int pot_mid = 2048;
boolean playing = true;

float minDist = 5;
float maxDist = 60; //in cm
float lowFreq = 110;
float octaves = 3;
float maxAmp = 0.35;
float currentFreq = 110;
float currentAmp = 0;
int prevJoySW = 0;

ArrayList<Layer> layers = new ArrayList<Layer>();
float layerGain = 0.12;
int lastBtn1Press = 0;
int maxLayers = 7;

Waveform[] shapes = {Waves.SINE, Waves.TRIANGLE, Waves.SAW, Waves.SQUARE};
String[] names = {"sine", "triangle", "saw", "square"};
int shape = 1;
boolean joyYReady = true;

int[] rhythms = {0, 1000, 500, 250};
String[] rhythmNames = {"constant", "1s", "1/2s", "1/4s"};
int rhythm = 0;
boolean joyXReady = true;

//display vars (AI-GENERATED, with edits)
int margin = 40;
int titleX, titleY, titleW;
int titleH = 100;
int headerY;              //top of the two header lines
int boxX, boxY, boxW, boxH; //big box that holds the layer lanes
int prevX, prevY, prevW, prevH; //cyan preview box
float previewLevel = 0;         //smoothed on/off for the preview's rhythm

PFont titleFont;
PFont bodyFont;

void setup() {

  fullScreen();
  frameRate(60);

  titleX = margin;
  titleY = margin;
  titleW = width - 2 * margin;
  
  titleFont = createFont("xxAmour-fort.ttf", 40);
  bodyFont = createFont("spacenotoriousrounded.otf", 28);

  headerY = titleY + titleH + 30;

  boxX = margin;
  boxY = headerY + 90;
  boxW = width - 2 * margin;
  boxH = height - boxY - margin;

  prevX = width / 2;
  prevY = headerY;
  prevW = width / 2 - margin;
  prevH = 70;

  minim = new Minim(this);
  out = minim.getLineOut();

  //from SynthesizeSound example sketch
  wave = new Oscil( 440, 0, Waves.TRIANGLE);

  moog = new MoogFilter(20000, 0.3);
  delay = new Delay(0.4, 0.0, true, true);

  mix = new Summer();

  //AUDIO CHAIN
  wave.patch(mix).patch(moog).patch(delay).patch(out);

  printArray(Serial.list());
  String portName = Serial.list()[13];
  port = new Serial(this, portName, 115200);
  port.bufferUntil('\n');
}

void serialEvent(Serial p) {
  String line = p.readStringUntil('\n'); //data received from serial port
  if (line == null) return;

  int[] v = int(split(trim(line), ','));
  if (v.length == 7) {
    dist = v[0];
    joyX = v[1];
    joyY = v[2];
    joySW = v[3];
    btn1 = v[4];
    btn2 = v[5];
    pot  = v[6];
  }
}

//display
void draw() {
  input();

  for (Layer l : layers) {
    l.update();
  }

  background(0);
  drawTitle();
  drawHeader();
  drawPreview();
  drawLayers();
}

void input() {

  //potentiometer: color effects
  applyCFX(pot);

  //distance sensor: pitch manipulation
  setPitch(dist);

  //play and pause
  if (joySW == 1 && prevJoySW == 0) {
    playing = !playing;
  }
  prevJoySW = joySW;

  selectShape();
  selectRhythm();

  //button 1: add new layer/save note
  if (btn1 == 1 && prevBtn1 == 0 && millis() - lastBtn1Press > 250) {
    if (currentAmp > 0.02 && layers.size() < maxLayers) {
      layers.add(new Layer());
    }
    lastBtn1Press = millis();
  }
  prevBtn1 = btn1;

  //button 2: clear all layers
  if (btn2 == 1 && prevBtn2 == 0) {
    for (Layer l : layers) {
      l.remove();
    }
    layers.clear();
  }
  prevBtn2 = btn2;

}

//cfx (adapted from moogFilterExample)
void applyCFX(int v) {

  int noFilterBoundary = 150;
  float freq;
  float rez;

  if (v < pot_mid - noFilterBoundary) {
    moog.type = MoogFilter.Type.LP;
    freq = map(v, 0, (pot_mid - noFilterBoundary), 200, 20000);
    rez = map(v, 0, (pot_mid - noFilterBoundary), 0.7, 0);
  } else if (v > pot_mid + noFilterBoundary) {
    moog.type = MoogFilter.Type.HP;
    freq = map(v, (pot_mid + noFilterBoundary), pot_max, 20, 4000);
    rez = map(v, (pot_mid + noFilterBoundary), pot_max, 0, 0.7);
  } else {
    moog.type = MoogFilter.Type.LP;
    freq = 2000;
    rez = 0;
  }

  float del = map(v, 0, pot_max, 0.1, 0);

  moog.frequency.setLastValue(freq);
  moog.resonance.setLastValue(rez);
  delay.delAmp.setLastValue(del);
}


void setPitch(int distance) {

  //adapted from SynthesizeSound
  float d = constrain(distance, minDist, maxDist);
  float t = map(d, maxDist, minDist, 0, 1);

  if (distance <= 0) {
    t = 0;
  }

  float amp = t * maxAmp;

  float freq = lowFreq * pow(2, t * octaves);

  if (!playing) {
    amp = 0;
  }

  currentAmp = lerp(currentAmp, amp, 0.2);
  currentFreq = lerp(currentFreq, freq, 0.2);

  wave.setAmplitude(currentAmp);
  wave.setFrequency(currentFreq);
}

void selectShape() {
  if (joyYReady && joyY > joystickCenter + deadband) {
    shape = (shape - 1 + shapes.length) % shapes.length;
    joyYReady = false;
  }
  else if (joyYReady && joyY < joystickCenter - deadband) {
    shape = (shape + 1) % shapes.length;
    joyYReady = false;
  }
  if (abs(joyY - joystickCenter) < deadband) joyYReady = true;

  wave.setWaveform(shapes[shape]);
}

void selectRhythm() {
  if (joyXReady && joyX > joystickCenter + deadband) {
    rhythm = (rhythm - 1 + rhythms.length) % rhythms.length;
    joyXReady = false;
  } else if (joyXReady && joyX < joystickCenter - deadband) {
    rhythm = (rhythm + 1) % rhythms.length;
    joyXReady = false;
  }
  if (abs(joyX - joystickCenter) < deadband) joyXReady = true;

}

class Layer {
  Oscil osc;
  Waveform wf;   
  String label;
  float freq;
  float curAmp = 0;
  int period;

  Layer() {
    freq = currentFreq;
    wf = shapes[shape];
    period = rhythms[rhythm];
    label = names[shape] + "  |  " + rhythmNames[rhythm] + "  |  " + round(freq) + " Hz";
    osc = new Oscil(freq, 0, wf);
    osc.patch(mix);
  }

  void update() {
    boolean on = true;
    if (period > 0) {
      on = (millis() % period) < period/2;
    }
    float target = (playing && on) ? layerGain : 0;
    curAmp = lerp(curAmp, target, 0.2);
    osc.setAmplitude(curAmp);
  }

//AI-GENERATED
  void display(float x, float y, float w, float h) {
    //lane outline, same width as the big box
    noFill();
    stroke(80);
    rect(x, y, w, h);

    //label in the corner
    fill(150);
    textFont(bodyFont);
    textSize(14);
    textAlign(LEFT, TOP);
    text(label, x + 10, y + 6);

    //wave height follows the volume, so pulsing layers visibly blink
    stroke(255, 15, 240);
    drawWaveShape(x, y, w, h, wf, freq, curAmp / layerGain);
  }

  void remove() {
    osc.unpatch(mix);
  }
}


// display functions (AI-GENERATED, with edits)-------------------------------------------------------------

//outlined title box, text to be added later
void drawTitle() {
  textFont(titleFont);
  textSize(40);
  stroke(255, 15, 240);
  strokeWeight(2);
  rect(titleX, titleY, titleW, titleH);
  strokeWeight(1);

  //set fill + size every frame, otherwise the title inherits whatever was drawn last
  fill(255);
  textAlign(CENTER, CENTER);
  text("theremeep", width / 2, titleY + titleH / 2);
}

//two lines: current wave shape and current rhythm
void drawHeader() {
  textAlign(LEFT, TOP);
  textFont(bodyFont);
  textSize(28);

  fill(150);
  text("wave:", margin, headerY);
  text("rhythm:", margin, headerY + 40);

  fill(255);
  text(names[shape], margin + 130, headerY);
  text(rhythmNames[rhythm], margin + 130, headerY + 40);
}

//big box with one lane per saved layer, stacked from the top
void drawLayers() {
  noFill();
  stroke(255);
  rect(boxX, boxY, boxW, boxH);

  float laneH = boxH / (float) maxLayers;
  for (int i = 0; i < layers.size(); i++) {
    layers.get(i).display(boxX, boxY + i * laneH, boxW, laneH);
  }
}

//draws a waveform inside a box (used by each layer lane and by the preview)
//level 0-1 sets the height, freq sets how many cycles fit
void drawWaveShape(float x, float y, float w, float h, Waveform wf, float freq, float level) {
  float mid = y + h / 2;
  float waveH = (h / 2 - 10) * level;

  //higher notes = more cycles squeezed in (110 Hz = 2 cycles, 880 Hz = 16)
  float cycles = freq / 55.0;
  float scroll = millis() / 1000.0 * 0.5; //slow drift so it looks alive

  noFill();
  beginShape();
  for (float px = 0; px <= w; px += 2) {
    float at = (px / w * cycles + scroll) % 1.0;  //position within one cycle, 0-1
    vertex(x + px, mid - wf.value(at) * waveH);   //wf.value gives -1 to 1
  }
  endShape();
}

//cyan box showing what the next saved note would look like
void drawPreview() {
  boolean handThere = currentAmp > 0.02;  //same check button 1 uses

  //blink with the selected rhythm, like a saved layer would
  int period = rhythms[rhythm];
  boolean on = true;
  if (period > 0) on = (millis() % period) < period / 2;
  float target = (handThere && on) ? 1 : 0;
  previewLevel = lerp(previewLevel, target, 0.2);

  noFill();
  stroke(0, 255, 255);
  rect(prevX, prevY, prevW, prevH);

  fill(0, 255, 255);
  textFont(bodyFont);
  textSize(14);
  textAlign(LEFT, TOP);
  String info = handThere ? names[shape] + "  |  " + rhythmNames[rhythm] + "  |  " + round(currentFreq) + " Hz" : "";
  text("preview:  " + info, prevX + 10, prevY + 6);

  stroke(0, 255, 255);
  drawWaveShape(prevX, prevY + 10, prevW, prevH - 10, shapes[shape], currentFreq, previewLevel);
}
