/*
 *  itemsMenu.h
 *  iPhone AI Dawn
 *
 *  Created by CORE LABS on 3/3/10.
 *  Copyright 2010 __MyCompanyName__. All rights reserved.
 *
 */

#ifndef _ITEMSMENU_H_
#define _ITEMSMENU_H_

#include "ofMain.h"
#include "constant.h"

class ItemsMenu {
	private:
		int				counter;
		int				globalcounter;
		int				level;
		float			time;
		float			countDownTimer;
	
	public:
		bool			countDown;

		ItemsMenu();
	
		void			draw();
		void			setLevel(int level);
		void			setCounter(int count);
		void			setTime(float timer);
		void			setCountDown(float timer);
		void			setGlobalCounter(int count);
};

#endif
