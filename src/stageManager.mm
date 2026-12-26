/*
 *  stageManager.mm
 *  iPhone AI Dawn
 *
 *  Created by CORE LABS on 3/4/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */


#include "stageManager.h"

StageManager::StageManager(){
	stage = 0;
	counter = 0;
	stageOne = NULL;
	stageTwo = NULL;
	stageThree = NULL;
	setStage(stage);
}

//methods
void StageManager::draw(){
	switch (stage) {
		case 0: //level 0
			stageOne->draw();
			break;
		case 1://level 1
			stageTwo->draw();
			break;
		case 2://level 2
			stageThree->draw();			
			break;
		case 3://finalStage
			break;
		default:
			break;
	}
}

void StageManager::freeStages(){
	if(stageOne){stageOne->close();delete stageOne;stageOne = NULL;}
	if(stageTwo){stageTwo->close();delete stageTwo;stageTwo = NULL;}
	if(stageThree){stageThree->close();delete stageThree;stageThree = NULL;}
}

void StageManager::setStage(int level){
	stage = level;
	switch (level) {
		case 0: //level 0
			freeStages();
			stageOne = new StageOne();
			break;
		case 1://level 1
			freeStages();
			stageTwo = new StageTwo();
			break;
		case 2://level 2
			freeStages();
			stageThree = new StageThree();
			break;
		case 3://finalStage
			freeStages();
			break;
		default:
			break;
	}
}

void StageManager::update(){
	switch (stage) {
		case 0: //level 0
			stageOne->update();
			break;
		case 1://level 1
			stageTwo->update();
			break;
		case 2://level 2
			stageThree->update();
			break;
		case 3://finalStage
			break;
		default:
			break;
	}
}

void StageManager::resetStage(){
	switch (stage) {
		case 0: //level 0
			stageOne->reset();
			break;
		case 1://level 1
			stageTwo->reset();
			break;
		case 2://level 2
			stageThree->reset();
			break;
		case 3://finalStage
			break;
		default:
			break;
	}
}
	
bool StageManager::checkHit(int x, int y){
	switch (stage) {
		case 0: //level 0
			return stageOne->checkHit(x, y);
			break;
		case 1://level 1
			return stageTwo->checkHit(x, y);
			break;
		case 2://level 2
			return stageThree->checkHit(x, y);
			break;
		case 3://finalStage
			return false;
			break;
		default:
			return false;
			break;
	}
	return false;
}

ofxVec3f StageManager::target(){
	switch (stage) {
		case 0:		return stageOne->target();
		case 1:		return stageTwo->target();
		case 2:		return stageThree->target();
		default:	return ofxVec3f();
	}
}

void StageManager::createItem(){
	switch (stage) {
		case 0: //level 0
			stageOne->createItem();
			break;
		case 1://level 1
			stageTwo->createItem();
			break;
		case 2://level 2
			stageThree->createItem();
			break;
		case 3://finalStage
			break;
		default:
			break;
	}
}

void StageManager::setCounter(int count){
	switch (stage) {
		case 0: //level 0
			stageOne->counter = count;
			break;
		case 1://level 1
			stageTwo->counter = count;
			break;
		case 2://level 2
			stageThree->counter = count;
			break;
		case 3://finalStage
			break;
		default:
			break;
	}
}

