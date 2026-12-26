#ifndef _TEST_APP
#define _TEST_APP


#include "ofMain.h"
#include "ofxMultiTouch.h"
#include "ofxVectorMath.h"
#include "ofxALSoundPlayer.h"
#include "newlevel.h"
#include "constant.h"

enum resetMenuType {RESET, CONTINUE};

#include "plane.h"
#include "circle.h"
#include "initMenu.h"
#include "resetMenu.h"
#include "itemsMenu.h"
#include "introStage.h"
#include "sound.h"
#include "stageManager.h"
#include "clock.h"


class testApp : public ofSimpleApp, public ofxMultiTouchListener{

	public:
	
		//vars
		int				counter;
		int				globalcounter;
		int				level;
		
		bool			menuScene;
		bool			resetPressed;
		bool			end;
		bool			introStageFlag;	
		bool			alertMessage;
		bool			gameOver;
		bool			resultStage;
	
		char			alertText[255];
	
		Sound			*soundSystem;
	
		//methods
		void setup();
		void update();
		void draw();

		void keyPressed  (int key);
		void keyReleased (int key);

		void mouseMoved(int x, int y );
		void mouseDragged(int x, int y, int button);
		void mousePressed(int x, int y, int button);
		void mouseReleased(int x, int y, int button);
		
		void touchDown(float x, float y, int touchId, ofxMultiTouchCustomData *data = NULL);
		void touchMoved(float x, float y, int touchId, ofxMultiTouchCustomData *data = NULL);
		void touchUp(float x, float y, int touchId, ofxMultiTouchCustomData *data = NULL);
		void touchDoubleTap(float x, float y, int touchId, ofxMultiTouchCustomData *data = NULL);
	
		void windowResized(int w, int h);
		void createPlane();
		void checkHit(int x, int y);
		void checkResetMenu(int x, int y);
		bool checkBeginButton(int x, int y);
		bool checkResetButton(int x, int y);
		bool checkPlaneHit(int x, int y);
	    void resetLevel();
	
		
	
	private:
		//vars
		float			zoomIn;
		bool			endStage;
		
		InitMenu		*menuInicio;
		ResetMenu		*menuReset;
		ItemsMenu		*menuItems;
		Plane			**plane;
		StageManager	*stageManager;
		IntroStage		*introStage;
		Clock			*clockUp;
		Clock			*clockDown;
	
		//methods
		void			initVars();
		void			checkHitIntroStage();
		void			checkHitMenuInicio();
		void			checkCountDownFinish();
		bool			checkChangeStage();
		void			checkResetPressed();
		void			resetOption(resetMenuType option);
		void			drawScene();

};

#endif

