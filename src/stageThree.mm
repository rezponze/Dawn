/*
 *  stageThree.cpp
 *  AIDawn
 *
 *  Created by Rez on 3/6/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#include "stageThree.h"
#include "Fx.h"

StageThree::StageThree(){

	angle	= 0.25f;
	counter	= 0;
	
	speedOfRotation = 0.4f;
	
	colorCube = 0xFFDE00;
	colorLines= 0xA4A18C;
	
	tam_cube = TAM_PLANE;
	
	allocateCubes();
	
}

void StageThree::draw(){
	fx::theme(colorCube, colorLines);
	glPushMatrix();
	glRotatef(angle, newlevel.rotation.x, newlevel.rotation.y, newlevel.rotation.z);
		fx::cube(target(), tam_cube, true, false);
		for (int i = 1; i <= counter; i++)
			fx::cube(cube[i]->centre(TAM_PLANE), TAM_PLANE, false, i == counter);
		for (int i = 1; i <= counter; i++)
			fx::link(target(), cube[i]->centre(TAM_PLANE), i == counter);
	glPopMatrix();
	angle ++;

}


void StageThree::update(){
	/// FUNCION CAMBIO DE ESTADO
	
	newlevel.set(counter);
	colorCube = newlevel.color;
	colorLines = newlevel.linesColor;
	for (int i = 0; i <= counter; i++){
		cube[i]->rotated(speedOfRotation, newlevel.rotation);
		//cube[i]->rotated();
	}
}

void StageThree::createItem(){
	if ((counter !=0)&&(counter <= MAX_N_PTS))
		cube[counter]->setPosition(newlevel.rotationFlag);
	fx::spawned();
	
}

void StageThree::reset(){
	counter = 0;
	
	//speedOfRotation = 0.2f;
	colorCube = 0xffde00;
	colorLines= 0xa4a18c;
	createItem();
}

bool StageThree::checkHit(int x, int y){
	//the core is the target: it grows with every hit
	float coreX, coreY, scale;
	if(!fx::screenPosition(target(), &coreX, &coreY, &scale))
		return false;
	float reach = tam_cube/2 + 20;
	if(fabsf(x - coreX) > reach || fabsf(y - coreY) > reach)
		return false;
	cube[0]->setPosition(cube[0]->x-1, cube[0]->y-1, cube[0]->z+1);
	tam_cube += 2;
	return true;
}

ofxVec3f StageThree::target(){
	return cube[0]->centre(tam_cube);
}

void StageThree::allocateCubes(){
	cube = new Cube*[MAX_N_PTS];
	for(int i = 0; i < MAX_N_PTS; i++){
		cube[i] = new Cube();
	}	
}

void StageThree::freeCubes(){
	for(int i = MAX_N_PTS-1; i >= 0; i--){
		delete cube[i];
	}	
	delete[] cube;
}

void StageThree::close(){
	freeCubes();
}
