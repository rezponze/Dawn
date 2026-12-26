/*
 *  resetMenu.mm
 *  iPhone AI Dawn
 *
 *  Created by CORE LABS on 3/2/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#include "resetMenu.h"
#include "Ui.h"

void ResetMenu::draw(){
	const int yellow = 0xFFDE00;
	ui::begin();
	ui::fill({ui::left(), ui::top(), ui::right()-ui::left(), ui::bottom()-ui::top()}, 0x050507, 0.72f);
	const ui::Rect panel = {ofGetWidth()/2-124.0f, 180, 248, 120};
	ui::fill(panel, 0x0A0A0C, 0.9f);
	ui::frame(panel, yellow, 0.6f);
	ui::text("RESET SYSTEM?", ofGetWidth()/2, 212, ui::MEDIUM, yellow, 1, ui::CENTER);
	ui::text("The clock is still running", ofGetWidth()/2, 230, ui::SMALL, yellow, 0.6f, ui::CENTER);
	ui::button(ui::confirmButton(), "RESET", yellow, false);
	ui::button(ui::cancelButton(), "CONTINUE", yellow, true);
	ui::end();
}
