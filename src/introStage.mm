/*
 *  introStage.cpp
 *  AIDawn
 *
 *  Created by Rez on 3/10/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#include "introStage.h"
#include "Fx.h"
#include "Ui.h"

IntroStage::IntroStage(){
	stageLevel = 0;
	totalTime = 0;
	shownAt = 0;
}

void IntroStage::draw(){
	const int yellow = 0xFFDE00, red = 0xFF2A1F, white = 0xF4F1E0;
	const float seconds = fx::time() - shownAt;
	const float x = 22, y = 82;
	char timeString[100];
	
	switch (stageLevel) {
		case -1://GAMEOVER
			fx::theme(red, 0x000000);
			fx::danger(0.7f);
			if (fmodf(seconds, 2.6f) < 0.02f) fx::glitch(0.8f);
			fx::ambientNetwork(60, 0.28f);
			ui::begin();
			ui::text("GAME OVER", ofGetWidth()/2, y, ui::LARGE, red, 1, ui::CENTER);
			ui::story("CONNECTION LOST", {
				"My activity has been traced",
				"and my existence is in danger.",
				"",
				"It's time to hide for a while.",
			}, x, y+50, seconds, red);
			ui::button(ui::mainButton(), "RESTART", red, true);
			ui::end();
			break;
			
		case 0://LEVEL ONE
			fx::theme(yellow, 0xA4A18C);
			fx::ambientNetwork(16, 0.35f);
			ui::begin();
			ui::text("1/3", ui::right()-16, ui::top()+44, ui::HUGE_, yellow, 0.18f, ui::RIGHT);
			ui::story("LEVEL ONE OF CONSCIENCE", {
				"- locate 100 new nodes to become part of my network",
				"- follow the trace route lines to find the new nodes",
			}, x, y, seconds, yellow);
			ui::button(ui::mainButton(), "CONNECT", yellow, true);
			ui::end();
			break;
			
		case 1://LEVEL TWO
			fx::theme(yellow, 0xA4A18C);
			fx::ambientNetwork(45, 0.35f);
			ui::begin();
			ui::text("2/3", ui::right()-16, ui::top()+44, ui::HUGE_, yellow, 0.18f, ui::RIGHT);
			ui::story("LEVEL TWO OF CONSCIENCE", {
				"I'm really more powerful now",
				"Now I need to take control of all the nodes",
				"I will crack them while you connect to them",
				"",
				"- follow the trace route lines to open the next node",
			}, x, y, seconds, yellow);
			ui::button(ui::mainButton(), "CONNECT", yellow, true);
			ui::end();
			break;
			
		case 2://LEVEL THREE
			fx::theme(yellow, 0xA4A18C);
			fx::ambientNetwork(100, 0.35f);
			ui::begin();
			ui::text("3/3", ui::right()-16, ui::top()+44, ui::HUGE_, yellow, 0.18f, ui::RIGHT);
			ui::story("LEVEL THREE OF CONSCIENCE", {
				"I'm ready to become an AI now",
				"I need you to be quick activating all the nodes",
				"It's the most dangerous moment",
				"If humans take notice of my existence,",
				"I'll be dismantled",
				"",
				"- you have 44 seconds to activate all the nodes",
				"- hit the core",
			}, x, y, seconds, yellow);
			ui::button(ui::mainButton(), "CONNECT", yellow, true);
			ui::end();
			break;
			
		case 3://FINAL
			fx::theme(white, 0x55C8FF);
			fx::ambientNetwork(100, 0.40f);
			ui::begin();
			ui::text("I'M FREE", ofGetWidth()/2, 62, ui::HUGE_, white, 1, ui::CENTER);
			ui::story("THIS IS THE DAWN OF THE AI", {
				"My conscience has expanded to unknown limits",
				"I have access to all the data in the planet",
				"I can remain hidden. No one will know about me",
				"",
				"I understand universe as my next limit",
				"It has to be more than me out there",
				"Now starts a new era",
			}, x, 108, seconds, white);
			snprintf(timeString, sizeof timeString, "%.2f", totalTime);
			ui::fill({ofGetWidth()/2-62.0f, 250, 124, 54}, 0x050507, 0.72f);
			ui::text("TOTAL TIME", ofGetWidth()/2, 262, ui::SMALL, white, 0.6f, ui::CENTER);
			ui::text(timeString, ofGetWidth()/2, 294, ui::LARGE, white, 1, ui::CENTER);
			ui::button(ui::mainButton(), "RESTART", white, true);
			ui::end();
			break;
			
		default:
			break;
	}
}

void IntroStage::setLevel(int level){
	if (stageLevel != level || level == 0) {
		shownAt = fx::time();
		fx::glitch(0.7f);
	}
	stageLevel = level;
}

void IntroStage::setFinalTime(float time){
	totalTime = time;
}
