/*
 *  itemsMenu.mm
 *  iPhone AI Dawn
 *
 *  Created by CORE LABS on 3/3/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#include "itemsMenu.h"
#include "Fx.h"
#include "Ui.h"

ItemsMenu::ItemsMenu(){
	counter = 0;
	time = 0.00f;
	globalcounter = 0;
	level = 0;
	countDownTimer = TIME_LIMIT;
	countDown = false;
}

void ItemsMenu::draw(){
	const int ink = 0xF4F1E0, accent = 0xFFDE00, red = 0xFF2A1F;
	const float l = ui::left()+14, r = ui::right()-14, t = ui::top(), b = ui::bottom();
	char text[MAX_STRING];
	
	ui::begin();
	
	//-------- Nodes in this layer
	snprintf(text, sizeof text, "LAYER %d/3", level+1);
	ui::text(text, l, t+20, ui::SMALL, ink, 0.55f);
	snprintf(text, sizeof text, "%03d", counter);
	ui::text(text, l, t+46, ui::LARGE, accent);
	ui::text("/100 nodes", l+ui::textWidth(text, ui::LARGE)+4, t+46, ui::SMALL, ink, 0.55f);
	
	//-------- Time
	ui::text("TIME", r, t+20, ui::SMALL, ink, 0.55f, ui::RIGHT);
	snprintf(text, sizeof text, "%.2f", time);
	ui::text(text, r, t+42, ui::MEDIUM, ink, 0.95f, ui::RIGHT);
	
	//-------- Progress, one tick per node
	const float step = (r-l)/100;
	for (int i = 0; i < 100; i++)
		ui::fill({l+i*step, t+54, step*0.6f, 3}, i < counter ? accent : ink, i < counter ? 0.95f : 0.13f);
	
	//-------- Count down
	if(countDown){
		const bool hurry = countDownTimer < 10;
		const float beat = hurry ? 0.65f+0.35f*sinf(fx::time()*12) : 1;
		if (hurry) fx::danger(1-countDownTimer/10);
		snprintf(text, sizeof text, "%.2f", countDownTimer);
		ui::text(text, ofGetWidth()/2, t+84, ui::LARGE, hurry ? red : ink, beat, ui::CENTER);
		const float w = 120*countDownTimer/TIME_LIMIT;
		ui::fill({ofGetWidth()/2-60.0f, t+90, 120, 2}, ink, 0.13f);
		ui::fill({ofGetWidth()/2-w/2, t+90, w, 2}, hurry ? red : accent, 1);
	}
	
	//-------- Bottom
	snprintf(text, sizeof text, "networks established: %d", globalcounter);
	ui::text("expand your network and become an AI", l, b-26, ui::SMALL, ink, 0.45f);
	ui::text(text, l, b-13, ui::SMALL, ink, 0.45f);
	ui::button(ui::resetButton(), "RESET", ink, false);
	
	ui::end();
}

void ItemsMenu::setLevel(int newLevel){
	level = newLevel;
}

void ItemsMenu::setCounter(int count){
	counter = count;
}

void ItemsMenu::setTime(float timer){
	time = timer;
}

void ItemsMenu::setCountDown(float timer){
	countDownTimer = timer;
}

void ItemsMenu::setGlobalCounter(int count){
	globalcounter = count;
}
