#pragma once
#include "ofMain.h"

class ofxVec3f {
public:
	float x, y, z;

	ofxVec3f(float x = 0, float y = 0, float z = 0) : x(x), y(y), z(z) {}
	void set(float nx, float ny, float nz) { x = nx; y = ny; z = nz; }

	// This vector rotated by `degrees` around `axis`.
	ofxVec3f rotated(float degrees, const ofxVec3f &axis) const {
		const float len = sqrtf(axis.x * axis.x + axis.y * axis.y + axis.z * axis.z);
		if (len == 0) return *this;
		const float ax = axis.x / len, ay = axis.y / len, az = axis.z / len;
		const float a = degrees * PI / 180.0, s = sinf(a), c = cosf(a), t = 1 - c;
		return ofxVec3f(
			x * (ax * ax * t + c)      + y * (ax * ay * t - az * s) + z * (ax * az * t + ay * s),
			x * (ay * ax * t + az * s) + y * (ay * ay * t + c)      + z * (ay * az * t - ax * s),
			x * (az * ax * t - ay * s) + y * (az * ay * t + ax * s) + z * (az * az * t + c));
	}
};
