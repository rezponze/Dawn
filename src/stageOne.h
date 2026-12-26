/*
 *  stageOne.h
 *  AIDawn
 *
 *  Created by CORE LABS on 3/5/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#ifndef _STAGEONE_H_
#define _STAGEONE_H_


#include "ofMain.h"
#include "plane.h"
#include "newlevel.h"

class StageOne {
	private:
		//vars
		Plane		**plane;
		
		
		float		speedOfRotation; // speed;
		
		NewLevel	newlevel;
		int			colorPlanes;
		int			colorLines;
		
		//methods
		void		allocatePlanes();
		void		freePlanes();

		
	public:
		//vars
		int			counter;
		
		//constructor
		StageOne();
		
		//methods
		void		draw(); //draw plane
		void		update();
		void		setStage(int level);
		bool		checkHit(int x, int y);
		void		createItem();
		void		reset();
		void		close();
		ofxVec3f	target(); //the node to hit next
	
};

#endif