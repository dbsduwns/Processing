import processing.sound.*;


SoundFile[] songs = new SoundFile[3]; 

Amplitude amp; // 볼륨 측정용
FFT fft;// 저/중/고음 측정용
int bands = 128; // 주파수를 128개로 쪼개서 분석 (이정도가 성능에 좋다고 해서..)

int currentSong = 0; 

float currentVolume = 0; // 현재 전체 볼륨 (0.0 ~ 1.0)

float xSpace;                              // 128 bands 를 1000px 크기에 맞게 변환
float currentX = 0;                        // 각 밴드의 X 좌표값을 저장할 변수

float currentY = 0;                        // 각 밴드의 Y 좌표 값을 저장할 변수
float gain = 4000.0;                        //  Y 증폭 값
 
float[] smoothValue = new float[128];                        // 그래프를 부드럽게 만들기 위한 변수
float smoothRate = 0.1;                     // 부드러움 정도

float margin;                                // 그래프 좌우 여백
float graphWidth;                            // 여백을 포함한 그래프 폭 설정

float targetValue = 0;
float currentValue = 0;
float newValue = 0;


void setup() {
  size(1000, 600);   
  background(255);
  
  songs[0] = new SoundFile(this, "Wind Scene.mp3");
  songs[1] = new SoundFile(this, "GUILTY LOVE.mp3");
  songs[2] = new SoundFile(this, "Can You Feel The Sunshine.mp3");
  
  amp = new Amplitude(this);
  fft = new FFT(this, bands); 
  songs[currentSong].loop();
  amp.input(songs[currentSong]);
  fft.input(songs[currentSong]); 
  
  margin = 50;                            // 좌우 여백
  graphWidth = width - margin * 2;        // 여백을 적용한 그래프 폭
  
  xSpace = graphWidth / (bands - 1);          // 128 bands -> 1000px 변환 식
}


void draw() {
  background(255); 
  currentVolume = amp.analyze();
  fft.analyze();
  
  for (int i = 0; i < bands; i++) {
   targetValue = fft.spectrum[i] * gain;
   
   float center = bands * 0.75;
   float sigma = bands / 4.0;
   
   float weight = exp(-pow(i - center, 2) / (2 * pow(sigma, 2)));
   
   targetValue *= weight * 3.0;
   
   currentValue = smoothValue[i];
   newValue = lerp(currentValue, targetValue, smoothRate);
   smoothValue[i] = newValue;
  }
  
  noFill();
  beginShape();
  
  currentX = 0 * xSpace;
  currentY = (height / 2) - (smoothValue[0]);
  curveVertex(currentX, currentY);
 for (int i = 0; i < bands; i ++) {
  
  currentX = margin + i * xSpace;
  currentY = (height / 1.5) - (smoothValue[i]);
  
  curveVertex(currentX, currentY);
 }
 curveVertex(currentX, currentY);
 endShape();

     
  // 노래 구분할 수 있게 임시로 텍스트 띄워둠
  fill(255, 0, 0);
  textSize(20);
  text("Song " + (currentSong + 1), 20, 30);
  
} // draw() 함수 끝

// 임시로 n 누르면 다음 곡으로 넘어가게 함
void keyPressed() {
  if (key == 'n' || key == 'N') {
    songs[currentSong].stop();
    currentSong++; 
    if (currentSong >= songs.length) {
      currentSong = 0;
    }
    songs[currentSong].loop();
    amp.input(songs[currentSong]);
    fft.input(songs[currentSong]);
  }
} 
