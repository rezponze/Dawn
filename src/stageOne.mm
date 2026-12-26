/*
 *  stageOne.mm
 *  AIDawn
 *
 *  Created by CORE LABS on 3/5/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#include "stageOne.h"
#include "Fx.h"

StageOne::StageOne(){
	counter = 0;
	
	speedOfRotation = 0.4f;
	
	colorPlanes		= 0xFFDE00;
	colorLines  = 0xA4A18C;
	allocatePlanes();
}


void StageOne::draw(){
	fx::theme(colorPlanes, colorLines);
	for (int i = 0; i <= counter; i++)
		fx::tile(plane[i]->centre(), TAM_PLANE, i == counter && i > 0);
	for (int i = 1; i <= counter; i++)
		fx::link(plane[i-1]->centre(), plane[i]->centre(), i == counter);
}

void StageOne::update(){
	/// FUNCION CAMBIO DE ESTADO
	newlevel.set(counter);
	colorPlanes = newlevel.color;
	colorLines = newlevel.linesColor;
	for (int i = 0; i <= counter; i++)
		plane[i]->rotated(speedOfRotation, newlevel.rotation);
	
}


//The hit area is the node plus a margin of 20, where the node is seen on screen
bool StageOne::checkHit(int x, int y){
	float nodeX, nodeY, scale;
	if(!fx::screenPosition(target(), &nodeX, &nodeY, &scale))
		return false;
	float reach = (TAM_PLANE/2 + 20)*scale;
	return fabsf(x - nodeX) <= reach && fabsf(y - nodeY) <= reach;
}

ofxVec3f StageOne::target(){
	return plane[counter]->centre();
}

void StageOne::createItem(){
	if ((counter !=0)&&(counter <= MAX_N_PTS))
		plane[counter]->setPosition(newlevel.rotationFlag);
	fx::spawned();
}

void StageOne::reset(){
	counter = 0;
	
	speedOfRotation = 0.2f;
	colorPlanes = 0xFFDE00;
	colorLines= 0xA4A18C;
	createItem();
}

void StageOne::allocatePlanes(){
	plane = new Plane*[MAX_N_PTS];
	for(int i = 0; i < MAX_N_PTS; i++){
		plane[i] = new Plane();
	}	
}

void StageOne::freePlanes(){
	for(int i = MAX_N_PTS-1; i >= 0; i--){
		delete plane[i];
	}	
	delete[] plane;
}

void StageOne::close(){
	freePlanes();
}
