/*ゲーム説明
キーを押してスタート
バーの上にボールを乗せて、クリアするまで上にボールを運んでいくゲーム
横の移動はカーソルの位置で操作
バーに当たってもボールは貫通できない
上に移動させたいときは、マウスをクリックすることでボールがジャンプ
ボールがバーから落ちて画面外にいくとゲームオーバー
コインを獲得するとポイントが増え、赤い弾丸に当たるとポイントが減少
ポイントが０になると落ちていなくてもゲームオーバー
一定時間進んでいくと、バーも動きだすようになる
さらに進んて行くと画面の進む速度が上がるようになる
*/
PlayGame playgame;
float totalPoint;
int count;
int r=223;
int g=252;
int b=251;
int r1;

// セットアップ
void setup() {
  size(500,600);          // ウインドウ設定
  noStroke();
  playgame=new PlayGame();
}
// 1フレームごとの描画処理
void draw() {
  background(255, 255, 255);     // 背景の初期化(フラッシュ)
  playgame.draw();
 
}


//ゲームのプレイ画面
class PlayGame {
  GameCharacter character;
  float characterY=height-height/2;
  PlayGame() {
    character=new GameCharacter(random(0, width/2), characterY-20, 40);
  }
  void draw() {
     background(r,g,b); 
     
     character.move();
     
    character.collision();
    character.jump();
    character.levelup();
    println(totalPoint);
    character.show();
    float finalpoint=totalPoint+200;
    fill(145,119,64);
    stroke(1);
   
    if(finalpoint>0){
    rect(0,10,finalpoint,10);
     fill(0, 0, 0);
        textSize(20);
        textAlign(CENTER, CENTER);
      text("Point : "+PApplet.parseInt(finalpoint), 55, 30);
  
    }
  }
}


//プレイキャラクター（転がすボール）
class GameCharacter {
  final float gravity = 9.8f/30;
  int bulletY=180;
  float characterY=height-height/2;
  float x;                          // ボールのX座標
  float y;                          // ボールのY座標
  float vx;                         // ボールのX軸速度
  float vy;                         // ボールのY軸速度
  int d;                          // ボールの直径
  boolean gameover;
  boolean jump;
  boolean jump1;
  boolean bullet1;
  Step[] step;
  Coin[] coin;
  Bullet[] bullet;

  GameCharacter(float x, float y, int d) {
    this.x = x;
    this.y = y;
    this.vx = 0;
    this.vy=1;
    this.d = d;
    jump=true;
    jump1=false;
    gameover=false;
    bullet1=false;
    step= new Step[9];
    coin =new Coin[9];
    step[0]=new Step(0, characterY+10, width*2/3, 15);
    step[1]=new Step(width/2+10, characterY-100, 230, 15);
    step[2]=new Step(width/4+20, characterY-200, width/3-20, 15);
    step[3]=new Step(width*4/5-20, characterY-280, 120, 15);
    step[4]=new Step(0, characterY-330, 140, 15);
    step[5]=new Step(width*2/5+10, characterY-400, 160, 15);
    step[6]=new Step(70, characterY-550, 120, 15);
    step[7]=new Step(420, characterY-480, 80, 15);
    step[8]=new Step(340, characterY-600, 80, 15);
    for (int i=0; i<step.length; i++) {
      coin[i]=new Coin(i, step);
    }

    bullet= new Bullet[4];
    for (int i=0; i<bullet.length; i++) {
      if (i%2==0) {
        bullet[i]=new Bullet(width+i*200, bulletY-i*300, -3);
      } else {
        bullet[i]=new Bullet(0-i*100, bulletY-i*300, 3);
      }
    }
  }

  // キャラクターの移動
  void move() {
    y+=vy;
    x+=vx;
    vy+=gravity;
    if (x-d/2<mouseX||x+d/2>mouseX) {
      vx=0;
    }
    if (x+d/2<=mouseX&&x<width-d/2) {  //カーソルの位置がキャラクターより右側なら右側に移動
      vx=3;
    }
    if (x-d/2>=mouseX&&x>d/2) {
      vx=-3;
    }
    for (int i=0; i<step.length; i++) {
     step[i].move();
     coin[i].move(step, i);
    }
    if (bullet1) {
      for (int i=0; i<bullet.length; i++) {
        if (i%2==0) {
          bullet[i].move1();
        } else {
          bullet[i].move2();
        }
      }
    }
  }
 
   void show() {
    if(totalPoint+200<0){
      fill(0, 0, 0);
        textSize(50);
        textAlign(CENTER, CENTER);
      text("Game Over!!", width / 2, height / 2);
    }
    else{
    //ボール
    noStroke();
    fill(0,0,0);
    for (int i=0; i<bullet.length; i++) {
      if(i%2==0){
    if(bullet[i].getDamage()){
     fill(255,0,0);
      }
      else{
        fill(0,0,0);}
    }
    else{
    if(bullet[i].getDamage()){
     fill(255,0,0);
      }
      else{
        fill(0,0,0);
      }
    }
    }
    ellipse(x, y, d, d);
    }
    for (int i=0; i<step.length; i++) {
      if (i%3==0) {
        fill(0, 0, 255);
      } else if (i%3==1) {
        fill(255,173,0);
      } else {
        fill(0, 255, 0);
      }
      step[i].show();
     
      fill(255, 0, 0);
      coin[i].show(step);
      
      coin[i].getting(x, y);
    }
    if (bullet1) {
      for (int i=0; i<bullet.length; i++) {
        if (i%2==0) {
         
          bullet[i].show1(step);
          bullet[i].attack1(x, y, d);
        } else {
          bullet[i].show2(step);
          bullet[i].attack2(x, y, d);
        
        }
      }
    }
    if(gameover){
      fill(0, 0, 0);
        textSize(50);
        textAlign(CENTER, CENTER);
      text("Game Over!!", width / 2, height / 2);
    }
      
  }
    void jump() {
    //板の上にいるときは転がる
    if (step[0].isRolling(x, y, d)||step[1].isRolling(x, y, d)||step[2].isRolling(x, y, d)
      ||step[3].isRolling(x, y, d)||step[4].isRolling(x, y, d)||step[5].isRolling(x, y, d)
      ||step[6].isRolling(x, y, d)||step[7].isRolling(x, y, d)||step[8].isRolling(x, y, d)) {
      vy=step[0].getVY();
      //板の上でマウスがクリックされるとジャンプする
      if (mousePressed) {
        if(step[0].getCount()<=2){
        vy=-8;
        vx=4;
        }
        if(step[0].getCount()>=3){
          vy=-10;
          if(step[0].getCount()>=5){
          vy=-12;
        }
        }
      }
    }
   
    for (int i=0; i<step.length; i++) {
      // characterX+characterD/4>x && characterX-characterD/4<x+w
      // ブロック下側に当たった場合
      if ((x+d/2> step[i].getX()) && (x-d/2<(step[i].getX() + step[i].getW()))
        && (y-d/2> (step[i].getY()+ step[i].getH()/2)) && (y-d/2<(step[i].getY() + step[i].getH()))) {
        vy=8;
      }
      // ブロック左側に当たった場合
      if ((x+d/2>= step[i].getX()) && (x<= (step[i].getX() + 5))
        && (y>= step[i].getY()) && (y <= (step[i].getY() + step[i].getH()))) {
        vx*=-1;
      }
    }
    for (int i=0; i<step.length; i++) {
      if (step[i].isRolling(x, y, d)) {
        y=step[i].getY()-d/2;
      }
    }
  }
  // 壁との衝突判定
  void collision() {
    if (x<=d/2) {    //左壁に当たると止まる
      vx=0;
      if (mouseX>x) {
        vx=3;
      }
    }
    if (x>=width-d/2) {  //右壁に当たると止まる
      vx=0;
      if (mouseX<x) {
        vx=-3;
      }
    }
    if (y <= d / 2) {  // 天井
      y = d / 2;
      vy = -vy;
    }
    if (y >= (height+d/2)) {  // 底面(ゲームオーバー)
      vx = 0;
      vy = 0;
      gameover=true;
    }
    if (step[0].getY()<5) {
      bullet1=true;
    }
   
  }
  
   //レベルアップ
    void levelup(){
      for(int i=0; i<step.length; i++){
       println("step"+step[0].getCount());
        if(step[0].getCount()>=5){
         step[i].setVy(1.1f);
         coin[i].setVY(1.1f);
          r=234;
          g=193;
          b=254;
         fill(255, 0, 0);
          textSize(30);
          textAlign(CENTER, CENTER);
          text("Final Level", 60, 100);
    }
       
       else if(step[0].getCount()>=3&&step[0].getCount()<=5){
        r=225;
        g=254;
        b=215;
         fill(255, 0, 0);
          textSize(30);
          textAlign(CENTER, CENTER);
          text("Level up", 60, 100);
         if(i%2==0){
          step[i].collision();
          coin[i].collision(step[i].getVX());
         }
         else{
           step[i].collision1();
           coin[i].collision1(step[i].getVX1());
         }
       }
       else if(step[0].getCount()>=5){
         if(step[8].isRolling(x, y, d)){
          fill(0, 0, 0);
        textSize(50);
        textAlign(CENTER, CENTER);
         text("Clear!!", width / 2, height / 2);
         }
      }
      }
        
    }

  boolean isGameover() {
    return gameover;
  }
   boolean getBullet() {
    return bullet1;
  }
   float getX() {
    return x;
  }
  float getY() {
    return y;
  }
  float getVY() {
    return vy;
  }
  float getD() {
    return d;
  }
  void setVy(float vy) {
    this.vy = vy;
  }
}

//段差
class Step {
  float x;
  float y;
  float vx;
  float vx1;
  float vy;
  float dw;
  int w;
  int h;
  boolean jump;
  int count; //段の移動の繰り返し回数

  Step(float x, float y, int w, int h) {
    this.x = x;
    this.y = y;
    this.vx = 0.6f;
    this.vx1=-0.6f;
    this.vy=0.7f;
    this.dw=1;
    this.w=w;
    this.h=h;
    jump=false;
    this.count=0;
  }
   void move() {
    y+=vy;
   
    //段が画面より下に行ったら上から新しく生まれる 
    if(count<5){
    if (y>height) {
      y=-100;    //新しく上から生成されるごとに位置、幅をずらす
      x+=20;
      w-=23;
    
      if (w<100) {
        w+=50;
      }
      if (x+w+40>width) {
        x-=70;
      }
      count++;   //段が生成される繰り返しの回数
      println("count"+count);
    }
  }
  }
  void show() {
    rect(x, y, w, h);
  }
  void collision() {
     x+=vx;
     
    if (x <0) {  // 左壁
      x = 0;
      vx = -vx;
    }
     else if (x +w>width) {  // 右壁
      vx = -vx;
    }  
   
  }
    void collision1() {
     x+=vx1;
    if (x <0) {  // 左壁
      x = 0;
      vx1 = -vx1;
    }
     else if (x +w>width) {  // 右壁
      vx1= -vx1;
    }  
  }
    
   boolean isRolling(float characterX, float characterY, float characterD) {
    return (characterX+characterD/2>x && characterX-characterD/2<x+w &&
      characterY+characterD/2>=y &&characterY+characterD/2<=y+h);
  }

   float getY() {
    return y;
  }
   float getVX() {
    return vx;
  }
   float getVX1() {
    return vx1;
  }
 float getX() {
    return x;
  }
   float getVY() {
    return vy;
  }
   int getH() {
    return h;
  }
  int getW() {
    return w;
  }
 int getCount() {
    return count;
  }
   void setVy(float vy) {
    this.vy = vy;
  }
   void setVx(float vx) {
    this.vx = vx;
  }
  void setX(float x) {
    this.x = x;
  }
}

//攻撃
class Bullet {
  float x;
  float y;
  float vx;
  float vy;
  float d;
  boolean damage;

  Bullet(float x, float y, float vx) {
    this.x=x;
    this.y=y;
    this.d=30;
    this.vx=vx;
    this.vy=0.7f;
    damage=false;
 
  }
  void move1() {
    x+=vx;
    y+=vy;
    if (x+d*2<0) {
      y=height/3;
      x=width+100;
    }  
  }
   void move2() {
    x+=vx;
    y+=vy;
    if (x>width) {
      y=height/3;
      x=-100;
    }
  }
  void show1(Step[] step) {
    if(step[0].getCount()<=6){
    fill(255, 0, 0);
    rect(x, y, d, d);
    triangle(x, y, x, y+d, x-d, y+d/2);
    }
  }
  void show2(Step[] step) {
    if(step[0].getCount()<7){
    fill(255, 0, 0);
    rect(x, y, d, d);
    triangle(x+d, y, x+d, y+d, x+2*d, y+d/2);
    }
  }
 
   void attack1(float characterX, float characterY, float characterD) {
    if (characterX+characterD/2>x-d &&characterX+characterD/2<x+d
      &&(characterY-characterD/2<y+d||characterY+characterD/2<y)) {
      damage=true;
      totalPoint-=0.5f;
    }
    else {
        damage=false;
    }
  }
  void attack2(float characterX, float characterY, float characterD) {
    if (characterX-characterD/2<x+2*d &&characterX+characterD/2>x
      &&(characterY-characterD/2<y+d||characterY+characterD/2<y)) {
      damage=true;
      
      totalPoint-=0.5f;
    } else {
      
      damage=false;
    }
  }
   boolean getDamage() {
    return damage;
  }
}

//コイン
class Coin {
  float x;
  float y;
  float vy;
  float d;
  int i;
   boolean attain;    //コインの獲得の判定

  Coin(int i, Step[] step) {
    this.d=40;
    this.x=random(step[i].getX()+d/2, step[i].getX()+step[i].getW()-d/2);
    this.y=step[i].getY()-d/2;
    this.i=i;
    this.vy=0.7f;
    attain=false;
  }
   void getting(float characterX, float characterY) {
    float dx=x-characterX;
    float dy=y-characterY;
    if (dx * dx + dy * dy <= d * d ) {
      attain=true;
      totalPoint+=0.7f;
    }
  }
 void move(Step[] step, int i) {
    y+=vy;
    if (y+d/2-1>=height) {
      y=-100-(d/2-1);
      x=random(step[i].getX()+d/2, step[i].getX()+step[i].getW()-d/2);
    }
  }

   void show(Step[] step) {
    if(step[0].getCount()<5){
    if (attain) {
      if (y+d/2>=height) {
        attain=false;
      }
    } else {
      fill(249, 237, 35);
      ellipse(x, y, d-10, d);
      fill(225,216,143);
      rect(x-5,y-13,10,28);
    }
  }
  }
  void collision(float vx) {
     x+=vx;
  }
   void collision1(float vx1) {
     x+=vx1;
  }
   boolean getAttain() {
    return attain;
  }
   float getY() {
    return y;
  }
 void setVY(float vy) {
    this.vy = vy;
  }
 
}


  
