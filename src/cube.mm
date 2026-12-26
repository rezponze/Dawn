/*
 *  cube.mm
 *  AIDawn
 *
 *  Created by CORE LABS on 3/8/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#include "cube.h"

Cube::Cube(){
	c.x = -5.0f; x = -5.0f;
	c.y = -5.0f; y = -5.0f;
	c.z =  5.0f; z =  5.0f;
	
	cubeColor = 0xFFDE00;
	lineColor = 0xA4A18C;
	
	cubeRotation.set(0, 1, 0);
	
	angle = 1.0f;
}

Cube::Cube(int posX, int posY, int posZ){
	c.x = posX; x = posX;
	c.y = posY; y = posY;
	c.z = posZ; z = posZ;
	
	cubeColor = 0xFFDE00;
	lineColor = 0xA4A18C;
	
	angle = 1.0f;
}

void Cube::setCubeColor(int color){
	cubeColor = color;
}

void Cube::setLineColor(int color){
	lineColor = color;
}

void Cube::setPosition(int posX, int posY, int posZ){
	c.x = posX; x = posX;
	c.y = posY; y = posY;
	c.z = posZ; z = posZ;
}

void Cube::setPosition(rotationType flag){
	switch (flag) {
		case X:
			//CASE X
			x = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((70)+ TAM_PLANE, (110)- TAM_PLANE);
			y = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((50)+ TAM_PLANE, (70)- TAM_PLANE);
			z = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((50)+ TAM_PLANE, (70)- TAM_PLANE);						
			break;
			
		case Y:
			//CASE Y
			x = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((50)+ TAM_PLANE, (70)- TAM_PLANE);
			y = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((50)+ TAM_PLANE, (150)- TAM_PLANE);
			z = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((50)+ TAM_PLANE, (70)- TAM_PLANE);
			break;
			
		case Z:
			//CASE Z
			x = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((50)+ TAM_PLANE, (70)- TAM_PLANE);
			y = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((50)+ TAM_PLANE, (70)- TAM_PLANE);
			z = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((70)+ TAM_PLANE, (110)- TAM_PLANE);					
			break;
			
		case XY:
			//CASE XY
			x = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			y = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			z = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			break;
			
		case YZ:
			//CASE YZ
			x = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			y = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			z = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			break;
			
		case XZ:
			//CASE XZ
			x = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			y = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			z = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			break;
			
		case X-YZ:
			//CASE X-YZ
			x = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			y = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			z = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((40)+ TAM_PLANE, (70)- TAM_PLANE);
			break;
			
		default:
			//CASE Y
			x = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((30)+ TAM_PLANE, (130)- TAM_PLANE);
			y = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((30)+ TAM_PLANE, (70)- TAM_PLANE);
			z = pow(-1.0f,int(ofRandom(1.5, 2.5)))*ofRandom((30)+ TAM_PLANE, (70)- TAM_PLANE);							
			break;
	}
	c.x = x;
	c.y = y;
	c.z = z;
}

void Cube::rotated(float speed, ofxVec3f rotation){
	//c = c.rotated(0.99f, rotation);
	//cubeRotation = rotation;
	//x = c.x;
	//y = c.y;
	//z = c.z;
}


ofxVec3f Cube::centre(float size){
	return ofxVec3f(c.x+size/2, c.y+size/2, c.z-size/2);
}
