int CenterX;
int CenterY;
PImage Nucleus;
color Red = color(255,0,32);
color Blue = color(30,135,180);
float InnerCircle = 400;
float OuterCircle = 1000;
float ElectronSize = 60;

int RedElectron = 2;
int BlueElectron = 8;
int PerPage = 10;

String[] Data;
ArrayList<String> Dates = new ArrayList<String>();
ArrayList<String> Values = new ArrayList<String>();

int Page = 0;
int PageCount = 1;

// Popup state
boolean PopupOpen = false;
int SelectedEntry = -1;
color SelectedColor;

float ArrowSize = 70;

void setup() {
  fullScreen();
  CenterX = width/2;
  CenterY = height/2;
  imageMode(CENTER);
  textAlign(CENTER, CENTER);

  Nucleus = loadImage("Nucleus.png");

  Data = loadStrings("Data.csv");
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

void draw()
{
  background(0);
  image(Nucleus, CenterX, CenterY);

  strokeWeight(20);
  stroke(255);
  noFill();
  circle(CenterX, CenterY, InnerCircle);
  circle(CenterX, CenterY, OuterCircle);

  for (int i = 0; i < RedElectron; i++) {
    float x = electronX(i, RedElectron, InnerCircle);
    float y = electronY(i, RedElectron, InnerCircle);
    drawElectron(x, y, Red, i);
  }
  for (int i = 0; i < BlueElectron; i++) {
    float x = electronX(i, BlueElectron, OuterCircle);
    float y = electronY(i, BlueElectron, OuterCircle);
    drawElectron(x, y, Blue, RedElectron + i);
  }

  drawArrows();


  fill(255);
  textSize(24);
  textAlign(LEFT, BOTTOM);
  text("Page " + (Page + 1) + " / " + PageCount, 30, height - 30);
  textAlign(CENTER, CENTER);

  if (PopupOpen) drawPopup();
}

int entryForSlot(int slot) {
  int idx = Page * PerPage + slot;
  return (idx < Dates.size()) ? idx : -1;
}

void drawElectron(float x, float y, color c, int slot) {
  fill(c);
  stroke(255);
  strokeWeight(3);
  circle(x, y, ElectronSize);

  int entry = entryForSlot(slot);
  fill(255);
  textSize(16);
  if (entry >= 0) {
    String[] d = split(Dates.get(entry), "/");
    text(d.length >= 2 ? d[0] + "/" + d[1] : Dates.get(entry), x, y);
  } else {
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

void mousePressed(){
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

void keyPressed() {
  if (key == ESC) {
    key = 0;
    if (PopupOpen) PopupOpen = false;
  } else if (keyCode == RIGHT && !PopupOpen && hasNext()) {
    Page++;
  } else if (keyCode == LEFT && !PopupOpen && hasPrev()) {
    Page--;
  }
}

void electronPressed(color c, int index){
  int slot = (c == Red) ? index : RedElectron + index;
  SelectedEntry = entryForSlot(slot); 
  SelectedColor = c;
  PopupOpen = true;
}
