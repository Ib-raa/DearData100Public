
import processing.sound.*;

Song[] songs;
SoundFile[] notes;

PImage jazz;
SoundFile saxSound;
boolean saxspinning = false;
float saxangle = 0;

int selectedsong = -1;
float scrollposition = 0;
float songspacing = 94;
float timelinestart = 45;
float timelineend = 825;
float timeliney = 470;
float detailx = 865;
float detaily = 150;
float boxwidth = 300;
float boxheight = 540;

void setup() {
  size(1200, 740);
  textFont(createFont("Arial", 15));

  notes = new SoundFile[12];
  for (int i = 0; i < notes.length; i++) {
    notes[i] = new SoundFile(this, "note" + i + ".wav");
  }

  jazz = loadImage("jazz.png");
  saxSound = new SoundFile(this, "sax_high.wav");

  String[] lines = loadStrings("songs.txt");
  songs = new Song[lines.length];

  for (int i = 0; i < lines.length; i++) {
    String[] parts = split(lines[i], '\t');
    songs[i] = new Song(parts[0], parts[1], parts[2], int(parts[3]), parts[4], parts[5], parts[6]);
  }
}

void draw() {
  background(247, 245, 239);
  drawheader();
  drawkey();
  drawsax();
  drawtimeline();
  drawpanel();
}

void drawsax() {
  imageMode(CENTER);

  pushMatrix();
  translate(585, 280);

  if (saxspinning) {
    rotate(saxangle);
    saxangle = saxangle + 0.015;
  }

  image(jazz, 0, 0, 260, 250);

  popMatrix();
  imageMode(CORNER);
}

void drawheader() {
  fill(35, 43, 48);
  textAlign(LEFT, TOP);
  textSize(27);
  text("100 Musical Discoveries", 355, 42);
  textSize(12);
  fill(105, 110, 110);
  text("Things I've Heard Whilst Outdoors", 357, 78);
  drawbutt(748, 54, false);
  drawbutt(800, 54, true);
}

void drawkey() {
  fill(210);
  stroke(220, 218, 210);
  rect(35, 120, 270, 170, 12);

  fill(70, 47, 50);
  textAlign(LEFT, TOP);
  textSize(15);
  text("key", 55, 133);

  fill(112, 151, 180);
  noStroke();
  circle(64, 174, 13);
  fill(55, 62, 65);
  textSize(12);
  text("recognised", 82, 166);

  noFill();
  stroke(112, 151, 180);
  strokeWeight(2);
  circle(64, 205, 13);
  noStroke();
  fill(55, 62, 65);
  text("not recognised", 82, 197);

  stroke(195, 145, 66);
  strokeWeight(2);
  for (int i = 0; i < 12; i++) {
    float angle = TWO_PI * i / 12;
    line(64 + cos(angle) * 5, 239 + sin(angle) * 5,
         64 + cos(angle) * 10, 239 + sin(angle) * 10);
  }
  noStroke();
  fill(112, 151, 180);
  circle(64, 239, 9);
  fill(55, 62, 65);
  text("asterisk: yes*", 82, 231);

  fill(105, 110, 110);
  textSize(11);
  text("size = rating     position = date", 55, 255);
  text("♫ = plays a random note", 55, 273);
}

void drawtimeline() {
  stroke(190, 190, 182);
  strokeWeight(2);
  line(timelinestart, timeliney, timelineend, timeliney);

  for (int i = 0; i < songs.length; i++) {
    float x = timelinestart + i * songspacing - scrollposition;
    if (x > timelinestart - 55 && x < timelineend + 55) {
      songs[i].display(x, timeliney, i == selectedsong);
    }
  }

  fill(105, 110, 110);
  noStroke();
  textAlign(LEFT, TOP);
  textSize(11);
  text("earlier", timelinestart, timeliney + 75);
  textAlign(RIGHT, TOP);
  text("later", timelineend, timeliney + 75);
}

void drawbutt(float x, float y, boolean right) {
  fill(255);
  stroke(210, 208, 200);
  rect(x, y, 40, 36, 8);
  stroke(55, 62, 65);
  strokeWeight(2);
  if (right) {
    line(x + 13, y + 18, x + 27, y + 18);
    line(x + 21, y + 12, x + 27, y + 18);
    line(x + 21, y + 24, x + 27, y + 18);
  } else {
    line(x + 27, y + 18, x + 13, y + 18);
    line(x + 19, y + 12, x + 13, y + 18);
    line(x + 19, y + 24, x + 13, y + 18);
  }
}

void drawpanel() {
  fill(255);
  stroke(170, 218, 210);
  rect(detailx, detaily, boxwidth, boxheight, 12);
  fill(40, 47, 50);
  textAlign(LEFT, TOP);
  textSize(16);
  text("song details", detailx + 20, detaily + 20);

  if (selectedsong == -1) {
    fill(110, 115, 115);
    textSize(13);
    text("click any song on the timeline to see its full information here.",
         detailx + 20, detaily + 65, boxwidth - 40, 120);
  } else {
    songs[selectedsong].displaydetails(detailx + 20, detaily + 65, boxwidth - 40);
  }
}

void mouseClicked() {

  if (mouseX > 505 && mouseX < 665 &&
      mouseY > 150 && mouseY < 410) {
    saxspinning = !saxspinning;
    saxSound.stop();
    saxSound.play();
    return;
  }

  if (mouseY >= 54 && mouseY <= 90 && mouseX >= 748 && mouseX <= 788) {
    scrollposition = scrollposition - 470;
    if (scrollposition < 0) {
      scrollposition = 0;
    }
  } else if (mouseY >= 54 && mouseY <= 90 && mouseX >= 800 && mouseX <= 840) {
    scrollposition = scrollposition + 470;
    float maxscroll = timelinestart + (songs.length - 1) * songspacing - timelineend;
    if (scrollposition > maxscroll) {
      scrollposition = maxscroll;
    }
  } else {
    selectedsong = -1;
    for (int i = 0; i < songs.length; i++) {
      float x = timelinestart + i * songspacing - scrollposition;
      if (x >= timelinestart - 50 && x <= timelineend + 50) {
        if (songs[i].ismouseover(mouseX, mouseY, x, timeliney)) {
          selectedsong = i;
        }
      }
    }

    if (selectedsong != -1) {
      for (int i = 0; i < notes.length; i++) {
        notes[i].stop();
      }
      notes[songs[selectedsong].notenum].play();
    }
  }
}

void keyPressed() {
  if (keyCode == RIGHT) {
    scrollposition = scrollposition + 470;
  }
  if (keyCode == LEFT) {
    scrollposition = scrollposition - 470;
  }
  float maxscroll = timelinestart + (songs.length - 1) * songspacing - timelineend;
  if (scrollposition < 0) {
    scrollposition = 0;
  }
  if (scrollposition > maxscroll) {
    scrollposition = maxscroll;
  }
}

class Song {
  String title;
  String artist;
  String date;
  int rating;
  boolean recognised;
  boolean asterisk;
  String asteriskvalue;
  String remark;
  float marksize;
  int notenum;

  Song(String songtitle, String songartist, String songdate, int songrating,
       String recognition, String star, String songremark) {
    title = songtitle;
    artist = songartist;
    date = songdate;
    rating = songrating;
    recognised = recognition.equals("Yes");
    asterisk = star.equals("Yes*");
    asteriskvalue = star;
    remark = songremark;
    marksize = map(rating, 1, 10, 18, 44);
    notenum = int(random(0, 12));
  }

  void display(float x, float y, boolean selected) {
    fill(75, 82, 84);
    noStroke();
    textAlign(CENTER, BOTTOM);
    textSize(10);
    text(date, x, y - marksize / 2 - 13);

    if (asterisk) {
      stroke(195, 145, 66);
      strokeWeight(2);
      for (int i = 0; i < 12; i++) {
        float angle = TWO_PI * i / 12;
        line(x + cos(angle) * marksize * 0.42, y + sin(angle) * marksize * 0.42,
             x + cos(angle) * marksize * 0.72, y + sin(angle) * marksize * 0.72);
      }
    }

    if (recognised) {
      fill(112, 151, 180);
    } else {
      noFill();
    }

    if (selected) {
      stroke(195, 145, 66);
      strokeWeight(3);
    } else {
      stroke(75, 115, 145);
      strokeWeight(2);
    }
    circle(x, y, marksize);
    noStroke();

    pushMatrix();
    translate(x, y);
    rotate(frameCount * 0.015);
    fill(40, 47, 50);
    textAlign(CENTER, CENTER);
    textSize(marksize * 0.72);
    text("♫", 0, 0);
    popMatrix();
  }

  boolean ismouseover(float mx, float my, float x, float y) {
    float clicksize = marksize / 2 + 9;
    if (asterisk) {
      clicksize = marksize * 0.72 + 9;
    }
    return dist(mx, my, x, y) < clicksize;
  }

  void displaydetails(float x, float y, float boxwidth) {
    fill(40, 47, 50);
    textAlign(LEFT, TOP);
    textSize(18);
    text(title, x, y, boxwidth, 55);

    fill(105, 110, 110);
    textSize(12);
    text("by: " + artist, x, y + 65, boxwidth, 45);

    fill(55, 62, 65);
    textSize(13);
    text("date: " + date, x, y + 125);
    text("rating: " + rating + "/10", x, y + 155);
    text("did i recognise: " + (recognised ? "yes" : "no"), x, y + 185);
    text("asterisk: " + asteriskvalue, x, y + 215);

    fill(105, 110, 110);
    textSize(11);
    text("remark", x, y + 265);
    fill(55, 62, 65);
    textSize(13);
    text(remark, x, y + 290, boxwidth, 145);
  }
}
