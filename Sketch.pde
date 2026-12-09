// Declaring my global variables to use throughout the code

int CenterX; // Stores X coordinates for the screens centre as an integer
int CenterY; // Stores Y coordinate for the screen as an integer
PImage Nucleus; // Allows me to save an Image for visualisation
color Red = color(255,0,32); // Saves the color for the inner ring of electrons keeping it consistent
color Blue = color(30,135,180); // Saves the colour for the outer ring of electrons
float InnerCircle = 400; // Saves the diameter for the inner cirlce ring allowing for decimals
float OuterCircle = 1000; // Same as Inner but for outer circle
float ElectronSize = 60; // Diameter for the electrons

int RedElectron = 2; // Number of electrons on inner ring for use in loops
int BlueElectron = 8; // number of electrons on outer ring for use in loops
int PerPage = 10; // Sets a max for each page

String[] Data; // Creates a String Array
ArrayList<String> Dates = new ArrayList<String>(); // List of dates from 1st column of data
ArrayList<String> Values = new ArrayList<String>(); // List of values from 2nd coloumn of data

int Page = 0; // Page starts at 0
int PageCount = 1; //Total number of pages that can change as more entries added

// Sets the popup state
boolean PopupOpen = false;
int SelectedEntry = -1;
color SelectedColor;

float ArrowSize = 70; // Diameter for the next buttons

// Setup which runs once at the start 

void setup() {
  fullScreen();
  CenterX = width/2;
  CenterY = height/2;
  imageMode(CENTER);
  textAlign(CENTER, CENTER);

// Sets full screen, calculates centre and changes where images start from and text positions

  Nucleus = loadImage("Nucleus.png"); // Loads my picture from the folder

  Data = loadStrings("Data.csv"); // Reads lines of the csv
  for (int i = 1; i < Data.length; i++) {
    String line = trim(Data[i]);
    if (line.length() == 0) continue;
    String[] dataItems = split(line, ",");
    if (dataItems.length < 2) continue;
    Dates.add(trim(dataItems[0]));
    Values.add(trim(dataItems[1]));
  }
  PageCount = max(1, ceil(Dates.size() / (float) PerPage));
}

// Code tha truns every frame

void draw()
{
  background(0); // Makes the background black
  image(Nucleus, CenterX, CenterY); // Nucleus is set in the centre

  strokeWeight(20); 
  stroke(255);
  noFill(); // Cosmetic changes to the rings
  circle(CenterX, CenterY, InnerCircle); // Generates The inner circle
  circle(CenterX, CenterY, OuterCircle); // Generates the outer Circle

  for (int i = 0; i < RedElectron; i++) { // Loops for the 2 Inner circles
    float x = electronX(i, RedElectron, InnerCircle);
    float y = electronY(i, RedElectron, InnerCircle);
    drawElectron(x, y, Red, i); // Draws it in red 
  }
  for (int i = 0; i < BlueElectron; i++) { // Loops 8 times for the outer circles
    float x = electronX(i, BlueElectron, OuterCircle);
    float y = electronY(i, BlueElectron, OuterCircle);
    drawElectron(x, y, Blue, RedElectron + i); // Draws it in blue 
  }

  drawArrows(); // calls the routine for drawing arrows


  fill(255);
  textSize(24);
  textAlign(LEFT, BOTTOM);
  text("Page " + (Page + 1) + " / " + PageCount, 30, height - 30);
  textAlign(CENTER, CENTER);

// Text for pages

  if (PopupOpen) drawPopup(); // If electron is clicked draws popup
}

int entryForSlot(int slot) { // converts an electron slot into a data entry index
  int idx = Page * PerPage + slot;
  return (idx < Dates.size()) ? idx : -1;
}

void drawElectron(float x, float y, color c, int slot) { 
  fill(c); // Fills w the electron color
  stroke(255);
  strokeWeight(3);
  circle(x, y, ElectronSize);

  int entry = entryForSlot(slot); // Finds what data entry belongs to the slot
  fill(255);
  textSize(16);
  if (entry >= 0) {
    String[] d = split(Dates.get(entry), "/");
    text(d.length >= 2 ? d[0] + "/" + d[1] : Dates.get(entry), x, y); // For displaying day/month
  } else { // If slot empty then it shows - 
    text("-", x, y);
  }
}

float nextArrowX() { return width - 120; }
float prevArrowX() { return 120; }
float arrowY()     { return CenterY; }

boolean hasNext() { return Page < PageCount - 1; }
boolean hasPrev() { return Page > 0; }

void drawArrows() {
  noStroke();
  if (hasNext()) drawArrow(nextArrowX(), arrowY(), 1);
  if (hasPrev()) drawArrow(prevArrowX(), arrowY(), -1);
}

void drawArrow(float x, float y, int dir) {
  boolean hover = dist(mouseX, mouseY, x, y) < ArrowSize/2;
  fill(hover ? color(255) : color(200));
  stroke(255);
  strokeWeight(3);
  circle(x, y, ArrowSize);
  fill(0);
  noStroke();
  float s = ArrowSize * 0.22;
  triangle(x + dir*s, y, x - dir*s, y - s*1.1, x - dir*s, y + s*1.1);
}

float popW() { return 640; }
float popH() { return 420; }

void drawPopup() {
  float w = popW(), h = popH();
  float x = CenterX - w/2, y = CenterY - h/2;

  stroke(255);
  strokeWeight(4);
  fill(50);
  rect(x, y, w, h);

  noStroke();
  fill(255);
  if (SelectedEntry < 0) {
    textSize(36);
    text("Entry empty", CenterX, CenterY);
  } else {
    textSize(38);
    text(Dates.get(SelectedEntry), CenterX, y + 65);

    String[] parts = split(Values.get(SelectedEntry), "+");
    textSize(28);
    float lineH = 42;
    float startY = y + 130;
    for (int i = 0; i < parts.length; i++) {
      if (startY + i * lineH > y + h - 60) break; 
      text(parts[i], CenterX, startY + i * lineH);
    }
  }

  fill(150);
}

float electronX(int i, int count, float diameter){
  float angle = TWO_PI * i / count - HALF_PI;
  return CenterX + cos(angle) * diameter / 2;
}

float electronY(int i, int count, float diameter){
  float angle = TWO_PI * i / count - HALF_PI;
  return CenterY + sin(angle) * diameter / 2;
}

void mousePressed(){ // Checks for when mouse is clicked
  if (PopupOpen) {
    PopupOpen = false;
    return;
  }

  if (hasNext() && dist(mouseX, mouseY, nextArrowX(), arrowY()) < ArrowSize/2) {
    Page++;
    return;
  }
  if (hasPrev() && dist(mouseX, mouseY, prevArrowX(), arrowY()) < ArrowSize/2) {
    Page--;
    return;
  }

  for(int i=0; i < RedElectron; i++){
    float x = electronX(i, RedElectron, InnerCircle);
    float y = electronY(i, RedElectron, InnerCircle);
    if(dist(mouseX, mouseY, x, y) < ElectronSize/2){
      electronPressed(Red, i);
      return;
    }
  }

  for(int i=0; i < BlueElectron; i++){
    float x = electronX(i, BlueElectron, OuterCircle);
    float y = electronY(i, BlueElectron, OuterCircle);
    if(dist(mouseX, mouseY, x, y) < ElectronSize/2){
      electronPressed(Blue, i);
      return;
    }
  }
}

void keyPressed() { // checks for when keys are pressed
  if (key == ESC) {
    key = 0;
    if (PopupOpen) PopupOpen = false;
  } else if (keyCode == RIGHT && !PopupOpen && hasNext()) {
    Page++;
  } else if (keyCode == LEFT && !PopupOpen && hasPrev()) {
    Page--;
  }
}

void electronPressed(color c, int index){ // Function for when electron is pressed which passes information on which electorn
  int slot = (c == Red) ? index : RedElectron + index;
  SelectedEntry = entryForSlot(slot); 
  SelectedColor = c;
  PopupOpen = true; // Displays selected electron
}
