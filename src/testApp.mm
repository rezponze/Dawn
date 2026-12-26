#include "testApp.h"
#include "Fx.h"
#include "Ui.h"


//--------------------------------------------------------------
void testApp::setup(){
	//set stage
	//ofSetFrameRate(35);
	
	//initialize vars
	menuInicio		= new InitMenu();
	menuReset		= new ResetMenu();
	menuItems		= new ItemsMenu();
	stageManager	= new StageManager();
	introStage		= new IntroStage();
	clockUp			= new Clock();
	clockDown		= new Clock(TIME_LIMIT);
	
	//set level for introStage=begin
	level = -1;
	
	counter = 0;
	globalcounter = 0;
	zoomIn = 0.0f;
	
	
	initVars();
	
    //set sound and bso
	soundSystem = new Sound(this);

	//touch
	//ofxMultiTouch.addListener(this);
}


//--------------------------------------------------------------
void testApp::update(){
	/// FUNCION CAMBIO DE ESTADO
	stageManager->update();
	
	//control countdown
	checkCountDownFinish();
	
	//update chronometer
	menuItems->setTime(clockUp->time());
	menuItems->setLevel(level);
	
	//the background glows with the music
	fx::energy(soundSystem->level());
}

//--------------------------------------------------------------
void testApp::draw(){
	/*if(alertMessage == true){
		ofSetColor(255,0,0);
		tempesta.drawString(alertText, ofGetWidth()*0.10,ofGetHeight()*0.70);
	}*/
	if (menuScene){
		//MENU INICIO
		menuInicio->draw();
	}else
	{
		if(!checkChangeStage()){
			drawScene();
			checkResetPressed();
		}
	}

}

//--------------RESET LEVEL ------------------------------------

void testApp::resetLevel() {
	counter = 0;
	menuItems->setCounter(counter);
	if(end){
		end = false;
		level = (level+1) % 5;
		stageManager->setStage(level);
		introStage->setLevel(level);
		introStageFlag = true;
		if (level==2){/*activate countdown*/menuItems->countDown = true;}
		if (level==3){
			clockDown->pause();
			introStageFlag = false;
			endStage = true;
			menuItems->countDown = false;
			soundSystem->setStage(level);
			introStage->setFinalTime(clockUp->time());
			resultStage = true; //RESTART button enabled
			clockUp->reset();			
		}
				
	}else{
		level = 0;
		initVars();
		menuScene				= false;
		menuItems->countDown	= false;
		introStageFlag			= true;
		introStage->setLevel(level);
		stageManager->setStage(level);
		stageManager->resetStage(); //o changeStage(level);
		soundSystem->setStage(level);
		globalcounter = 0;
		menuItems->setGlobalCounter(globalcounter);
	}
			
}

//--------------CHECK HIT---------------------------------------

void testApp::checkHit (int x, int y){
	//Initial menu
	if (menuScene){
		if (checkBeginButton(x, y)) checkHitMenuInicio();
		return;
	}
	
	//Intro stage
	if (introStageFlag){
		if (checkBeginButton(x, y)) checkHitIntroStage();
		return;
	}
	
	//GameOver and final stage
	if (gameOver || resultStage){
		if (checkBeginButton(x, y)){
			gameOver = false;
			resultStage = false;
			clockDown->reset();
			clockUp->reset();
			resetLevel();
			soundSystem->set(RESET_CONFIRMED);
		}
		return;
	}
	
	//diving into the next level
	if (end) return;
	
	//Reset menu
	if (resetPressed){
		checkResetMenu(x, y);
		return;
	}
	if (checkResetButton(x, y)){
		resetPressed = true;
		return;
	}
	
	//Node HIT
	ofxVec3f node = stageManager->target();
	if (stageManager->checkHit(x, y)){
		//check if init game
		if (counter == 0) {
			if (level == 0) clockUp->start();
			else if (level != 2) clockUp->cont();
		}
		counter++;
		globalcounter++;
		menuItems->setCounter(counter);
		menuItems->setGlobalCounter(globalcounter);
		stageManager->setCounter(counter);
		stageManager->createItem();
		
		//every 10 nodes the network mutates
		bool special = counter%10 == 0;
		soundSystem->set(NORMAL_HIT);
		if (special) soundSystem->set(SPECIAL_HIT);
		fx::burst(node, special);
		
		//layer complete
		if (counter+1 == MAX_N_PTS){
			end = true;
			clockUp->pause();
			clockDown->pause();
		}
	}
}

//--------------------------------------------------------------
void testApp::keyPressed  (int key){
	//Return and space press the main button, Escape opens and closes the reset menu
	bool playing = !(menuScene || introStageFlag || gameOver || resultStage || end);
	if (key == '\r' || key == 3 || key == ' '){
		ui::Rect button = ui::mainButton();
		if (!playing && !end) checkHit(button.x+button.w/2, button.y+button.h/2);
	}else if (key == 27 && playing){
		resetPressed = !resetPressed;
	}
}
//--------------------------------------------------------------
void testApp::touchDown(float x, float y, int touchId, ofxMultiTouchCustomData *data){
	//printf("touchDown: %i, %i %i\n", x, y, touchId);
}
//--------------------------------------------------------------
void testApp::touchMoved(float x, float y, int touchId, ofxMultiTouchCustomData *data){
	//printf("touch %i moved at (%i,%i)\n", touchId, x,y);
}
//--------------------------------------------------------------
void testApp::touchUp(float x, float y, int touchId, ofxMultiTouchCustomData *data){
	//printf("touch %i up at (%i,%i)\n", touchId, x,y);
}
//--------------------------------------------------------------
void testApp::touchDoubleTap(float x, float y, int touchId, ofxMultiTouchCustomData *data){
	//printf("touch %i double tap at (%i,%i)\n", touchId, x,y);
}
//--------------------------------------------------------------
void testApp::keyReleased  (int key){
}

//--------------------------------------------------------------
void testApp::mouseMoved(int x, int y ){
}

//--------------------------------------------------------------
void testApp::mouseDragged(int x, int y, int button){
}

//--------------------------------------------------------------
void testApp::mousePressed(int x, int y, int button){
	
	checkHit(x,y);		
}

//--------------------------------------------------------------
void testApp::mouseReleased(int x, int y, int button){
}
//--------------------------------------------------------------
void testApp::windowResized(int w, int h){

}

//--------------------------------------------------------------
void testApp::checkResetMenu(int x, int y){
	if (ui::confirmButton().contains(x, y))		resetOption(RESET);
	else if (ui::cancelButton().contains(x, y))	resetOption(CONTINUE);
}

//--------------------------------------------------------------
void testApp::resetOption(resetMenuType option){
	switch (option) {
		case RESET:
			clockDown->stop();
			clockUp->reset();
			resetLevel();
			soundSystem->set(RESET_CONFIRMED);
			resetPressed = false;
			break;
		case CONTINUE:
			resetPressed = false;
			break;
		default:
			break;	
	}
}

//--------------------------------------------------------------
bool testApp::checkBeginButton(int x, int y){
	return ui::mainButton().contains(x, y);
}

//--------------------------------------------------------------
bool testApp::checkResetButton(int x, int y){
	return ui::resetButton().contains(x, y);
}

//--------------------------------------------------------------
void testApp::initVars(){
	//initialize boolean vars
	menuScene		= true;
	resetPressed	= false;
	end				= false;
	introStageFlag	= false;
	alertMessage	= false;
	endStage		= false;
	gameOver		= false;
	resultStage		= false;
}

//--------------------------------------------------------------
void testApp::checkHitMenuInicio(){
	// disable menu
	menuScene=false;
	introStage->setLevel(level+1);
	introStageFlag = true;
	printf("MENU DISABLED\n");
}

//--------------------------------------------------------------
void testApp::checkHitIntroStage(){
	if(level == -1){
		soundSystem->set(BEGIN);
		level++;
	}else{
		if (level == 2) {
			clockDown->start();
			clockUp->cont();
		}
		soundSystem->setStage(level);
	}
	introStageFlag = false;
	
}

//--------------------------------------------------------------
void testApp::checkCountDownFinish(){
	if (level == 2) { 
		if(clockDown->total == 0.0f){
			introStage->setLevel(-1); //GameOver
			if(!gameOver){soundSystem->set(GAMEOVER); gameOver = true;}
			introStageFlag=false; endStage = true;
		}else{
			menuItems->setCountDown(clockDown->countdown());
		}
	}
}

//--------------------------------------------------------------
//--------------------------------------------------------------
void testApp::drawScene(){
	float zoom = 0;
	//dive through the network at the end of the level
	if (end) {
		zoomIn += 0.07f;
		zoom = pow(zoomIn, 3)*50;
		if(zoom > 900){
			zoomIn = 0.0f;
			fx::flash(0.8f);
			resetLevel();
			return;
		}
	}
	fx::beginStage(zoom);
	stageManager->draw();
	fx::endStage();
	if(level != 3 && !end) menuItems->draw();
}

//--------------------------------------------------------------
bool testApp::checkChangeStage(){
	if((introStageFlag) || (endStage)){
		introStage->draw();
		return true;}
	return false;
}

//--------------------------------------------------------------
void testApp::checkResetPressed(){
	if(resetPressed)
		menuReset->draw();
}