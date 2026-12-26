/*
 *  introStage.h
 *  AIDawn
 *
 *  Created by Rez on 3/10/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#ifndef _INTROSTAGE_H_
#define _INTROSTAGE_H_

#include "ofMain.h"

class IntroStage {
	private:
		int				stageLevel;
		float			totalTime;
		float			shownAt;
		
	public:
		IntroStage();
		
		void			draw(); 
		void			setLevel(int level);
		void			setFinalTime(float time);
};

#endif
