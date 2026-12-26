/*
 *  stageManager.h
 *  iPhone AI Dawn
 *
 *  Created by CORE LABS on 3/4/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#ifndef _STAGEMANAGER_H_
#define _STAGEMANAGER_H_

#include "stageOne.h"
#include "stageTwo.h"
#include "stageThree.h"

class StageManager {
	private:
		//vars
		Plane		**plane;
		int			stage;
		int			counter;
	
		StageOne	*stageOne;
		StageTwo	*stageTwo;
		StageThree	*stageThree;
		
		
		//methods
		void		freeStages();
		
	public:
		//vars
		//constructor
		StageManager();
		
		//methods
		void		draw(); //draw plane
		void		update();
		void		setStage(int level);
		bool		checkHit(int x, int y);
		ofxVec3f	target(); //the node to hit next
		void		createItem();
		void		resetStage();
		void		setCounter(int count);
	
};

#endif