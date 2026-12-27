/* SHA-256 (single block, len <= 55) */
__constant uint SHA256_K[64] = {
	0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
	0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
	0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
	0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
	0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
	0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
	0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
	0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2
};

static uint sha256_rotr(uint x, uint n) { return (x >> n) | (x << (32 - n)); }
static uint sha256_ch(uint x, uint y, uint z) { return (x & y) ^ (~x & z); }
static uint sha256_maj(uint x, uint y, uint z) { return (x & y) ^ (x & z) ^ (y & z); }

void sha256_single(const uchar *msg, uint len, uchar out[32]) {
	uchar block[64];
	uint w[16];
	uint h[8];
	const uint init[8] = { 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19 };

	for (uint i = 0; i < 64; ++i) block[i] = 0;
	for (uint i = 0; i < len; ++i) block[i] = msg[i];
	block[len] = 0x80;
	uint bits = len * 8;
	block[60] = (bits >> 24) & 0xff;
	block[61] = (bits >> 16) & 0xff;
	block[62] = (bits >> 8) & 0xff;
	block[63] = bits & 0xff;

	for (uint i = 0; i < 16; ++i) {
		w[i] = ((uint)block[i * 4] << 24) | ((uint)block[i * 4 + 1] << 16) | ((uint)block[i * 4 + 2] << 8) | (uint)block[i * 4 + 3];
	}
	for (uint i = 0; i < 8; ++i) h[i] = init[i];

	uint a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
	for (uint r = 0; r < 64; ++r) {
		uint wi;
		if (r < 16) wi = w[r];
		else {
			uint s0 = sha256_rotr(w[(r - 15) & 15], 7) ^ sha256_rotr(w[(r - 15) & 15], 18) ^ (w[(r - 15) & 15] >> 3);
			uint s1 = sha256_rotr(w[(r - 2) & 15], 17) ^ sha256_rotr(w[(r - 2) & 15], 19) ^ (w[(r - 2) & 15] >> 10);
			wi = w[r & 15] = w[r & 15] + s0 + w[(r - 7) & 15] + s1;
		}
		uint S1 = sha256_rotr(e, 6) ^ sha256_rotr(e, 11) ^ sha256_rotr(e, 25);
		uint ch = sha256_ch(e, f, g);
		uint temp1 = hh + S1 + ch + SHA256_K[r] + wi;
		uint S0 = sha256_rotr(a, 2) ^ sha256_rotr(a, 13) ^ sha256_rotr(a, 22);
		uint maj = sha256_maj(a, b, c);
		uint temp2 = S0 + maj;
		hh = g; g = f; f = e; e = d + temp1; d = c; c = b; b = a; a = temp1 + temp2;
	}
	h[0] += a; h[1] += b; h[2] += c; h[3] += d; h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
	for (uint i = 0; i < 8; ++i) {
		out[i * 4] = (h[i] >> 24) & 0xff;
		out[i * 4 + 1] = (h[i] >> 16) & 0xff;
		out[i * 4 + 2] = (h[i] >> 8) & 0xff;
		out[i * 4 + 3] = h[i] & 0xff;
	}
}

void sha256d_single(const uchar *msg, uint len, uchar out[32]) {
	uchar tmp[32];
	sha256_single(msg, len, tmp);
	sha256_single(tmp, 32, out);
}
