/*
 *  stageTwo.cpp
 *  AIDawn
 *
 *  Created by Rez on 3/5/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#include "stageTwo.h"
#include "Fx.h"


StageTwo::StageTwo(){
	counter = 0;
	
	speedOfRotation = 0.4f;
	
	color = 0xFFDE00;
	colorLines= 0xA4A18C;
	allocateCircles();

}


void StageTwo::draw(){
	fx::theme(color, colorLines);
	for (int i = 0; i <= counter; i++)
		fx::orb(circle[i]->centre(), 2*RADIUS_CIRCLE, i == counter && i > 0);
	for (int i = 1; i <= counter; i++)
		fx::link(circle[i-1]->centre(), circle[i]->centre(), i == counter);
}

void StageTwo::update(){
	/// FUNCION CAMBIO DE ESTADO
	
	newlevel.set(counter);
	color = newlevel.color;
	colorLines = newlevel.linesColor;
	for (int i = 0; i <= counter; i++)
		circle[i]->rotated(speedOfRotation, newlevel.rotation);
	
}

//The hit area is the node plus a margin of 20, where the node is seen on screen
bool StageTwo::checkHit(int x, int y){
	float nodeX, nodeY, scale;
	if(!fx::screenPosition(target(), &nodeX, &nodeY, &scale))
		return false;
	float reach = (TAM_PLANE/2 + 20)*scale;
	return fabsf(x - nodeX) <= reach && fabsf(y - nodeY) <= reach;
}

ofxVec3f StageTwo::target(){
	return circle[counter]->centre();
}

void StageTwo::createItem(){
	if ((counter !=0)&&(counter <= MAX_N_PTS))
		circle[counter]->setPosition(newlevel.rotationFlag);
	fx::spawned();
}

void StageTwo::reset(){
	counter = 0;
	
	speedOfRotation = 0.2f;
	color = 0xffde00;
	colorLines= 0xa4a18c;
	createItem();
}

void StageTwo::allocateCircles(){
	circle = new Circle*[MAX_N_PTS];
	for(int i = 0; i < MAX_N_PTS; i++){
		circle[i] = new Circle();
	}	
}

void StageTwo::freeCircles(){
	for(int i = MAX_N_PTS-1; i >= 0; i--){
		delete circle[i];
	}	
	delete[] circle;
}

void StageTwo::close(){
	freeCircles();
}
