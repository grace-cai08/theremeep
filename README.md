# theremeep

Theremeep is a playful instrument-robot inspired by the theremin, adapted from my second project for this class (microdjcontroller). An object's distance from the sensor generates different noises, which can then be layered and modified by using the other components.

## Preview

![](/media/preview.gif)

## Required components

* ESP32/LilyGo TTGO T-Display
* Half-sized breadboard
* Button x2
* Potentiometer
* Joystick
* 9 female/male wires
* jumper wires
* HC-SR04 Distance sensor
* 3D printer access (optional)
* 12x heat-set inserts (optional)

## Project Structure

```
.
├── 3d-models    #stl files containing 3d models used for project
│   ├── joystick-case.stl
│   ├── main-body.stl
│   ├── main-lid.stl
│   ├── sensor-body.stl
│   └── sensor-lid.stl
├── README.md
├── arduino
│   ├── SR04.cpp
│   ├── SR04.h
│   ├── arduino.ino    #sends serial data to processing and draws face on ESP32
│   └── keywords.txt
├── media
│   ├── final-fritzing-diagram.png
│   └── preview.gif
└── theremeep
    ├── data
    │   ├── spacenotoriousrounded.otf
    │   └── xxAmour-fort.ttf
    └── theremeep.pde    #main program

```

## System Diagram

![](/media/final-fritzing-diagram.png)

### ESP32 Pin connections

In case the digits on the diagram are difficult to read, below is a list of each component and the ESP32 pin it is connected to in order for the program to run.

|Component|ESP32 Pin|
|---|---|
|HC-SR04 trig|27|
|HC-SR04 echo|33|
|Joystick VRx|13|
|Joystick VRy|15|
|Joystick SW|22|
|Potentiometer|36|
|Button 1|2|
|Button 2|25|


## Recreation
These instructions assume that the user already has the Arduino IDE installed, Processing installed, and the required hardware components.

1. Clone this repository by either clicking the download icon or with `git clone https://github.com/grace-cai08/theremeep.git`
2. Assemble the components. (See the Fritzing diagram)
3. Run `arduino.ino`, open the serial montior and make sure that you can see input streams from all components. Close the monitor afterwards.
4. Run `theremeep.pde`, ensure that the port number (for the ESP32) and baud rate is correct.
5. The program is supposed to run at full screen, press `Esc` to exit.

If you would like to print the enclosures made for this project, follow the below instructions:
1. Install all the `.stl` files from the 3d-models folder.
2. Upload the files to your 3d print software of choice (I used Ultimaker Cura)
3. None of the pieces need supports, send it to the printer/save it to your drive and your enclosures are ready!

*Note: the joystick case (`joystick-case.stl`) was found at ![this link](https://makerworld.com/en/models/558469-joystick-module-protection-case#profileId-477600). Credits to designer Simple.

## Instrument functions

Below is a quick summary of what each component function is programmed to do:

- Placing your hand or any object over the distance sensor will generate a oscillator noise. Move it closer for a higher pitch, and further away for a lower pitch.
- Tilting the joystick along its Y axis changes the shape of the oscillator's wave, changing the texture of the generated noise (e.g. sine wave sounds more muted and muffled, saw wave is sharper and noisier)
- Tilting the joystick along its X axis changes the rhythm of the generated noise/frequency at which the note is played. The available settings are constant, play every 1s, every 1/2s, and every 1/4s.
- Button 1 (red in this case) saves the current sound and adds it to your layers shown on the screen. The maximum number of layers you can add is 7.
- Button 2 (black in this case) clears all saved sounds.
- Turning the potentiometer allows you to filter for hi-pass and lo-pass noises in the entire project.
