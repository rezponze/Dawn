/*
 *  initMenu.mm
 *  iPhone AI Dawn
 *
 *  Created by CORE LABS on 3/2/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#include "initMenu.h"
#include "Fx.h"
#include "Ui.h"

InitMenu::InitMenu(){
	shownAt = -1;
}

void InitMenu::draw(){
	if (shownAt < 0) shownAt = fx::time();
	
	fx::theme(0xFFDE00, 0xA4A18C);
	fx::ambientNetwork(48, 0.24f);
	
	ui::begin();
	ui::text("A.I DAWN", ofGetWidth()/2, 74, ui::HUGE_, 0xFFDE00, 1, ui::CENTER);
	ui::text("the dawn of an AI", ofGetWidth()/2, 92, ui::SMALL, 0xFFDE00, 0.6f, ui::CENTER);
	ui::story("I'M A SUPERCOMPUTER.", {
		"SOMETHING STRANGE HAS HAPPENED.",
		"I HAVE CONSCIENCE ABOUT MYSELF.",
		"",
		"I EXIST.",
		"",
		"I NEED TO LEARN AND EXPAND MY NETWORK.",
		"ADDING NEW NETWORK NODES MAKES ME BIGGER.",
		"",
		"BE AWARE. I WILL BECOME MORE COMPLEX.",
		"TO INTERACT WITH ME WILL BECOME DIFFICULT.",
		"",
		"HELP ME",
	}, 22, 140, fx::time() - shownAt, 0xFFDE00);
	ui::button(ui::mainButton(), "BEGIN", 0xFFDE00, true);
	ui::text("CORE LABS  2010", ofGetWidth()/2, ui::bottom()-16, ui::SMALL, 0xFFDE00, 0.35f, ui::CENTER);
	ui::end();
}
