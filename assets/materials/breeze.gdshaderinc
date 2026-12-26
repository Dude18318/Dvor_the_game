// World-space gusts reach neighbouring crowns a little later.
float breeze(vec2 location, float seconds) {
	float phase = dot(location, vec2(0.31, 0.17));
	float gust = 0.65 + 0.35 * sin(seconds * 0.57 - phase * 0.46);
	return gust * (0.74 * sin(seconds * 1.84 - phase) +
		0.26 * sin(seconds * 3.21 - phase * 1.27));
}
