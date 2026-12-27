#define CHAIN_VERSION 0x00
/* Base58Check encoding (25-byte payload -> 35-char zero-padded base58 string;
 * the 34-character address is the last 34 characters, out35[1..34]). */
__constant uchar B58_ALPHABET[58] = {
	49,50,51,52,53,54,55,56,57,65,66,67,68,69,70,71,72,74,75,76,77,78,80,81,82,83,84,85,86,87,88,89,90,
	97,98,99,100,101,102,103,104,105,106,107,109,110,111,112,113,114,115,116,117,118,119,120,121,122
};

void base58check_payload(const uchar payload25[25], uchar out35[35]) {
	const uint B5 = 656356768u; /* 58^5 */
	uint limbs[7];
	for (int j = 0; j < 7; ++j) limbs[j] = 0;
	for (int i = 0; i < 25; ++i) {
		ulong carry = payload25[i];
		for (int j = 0; j < 7; ++j) {
			ulong cur = (ulong)limbs[j] * 256UL + carry;
			limbs[j] = (uint)(cur % B5);
			carry = cur / B5;
		}
	}
	uchar digits[35];
	for (int j = 0; j < 7; ++j) {
		uint x = limbs[j];
		for (int k = 0; k < 5; ++k) { digits[j * 5 + k] = (uchar)(x % 58u); x /= 58u; }
	}
	for (int p = 0; p < 35; ++p) out35[p] = B58_ALPHABET[digits[34 - p]];
}

/* 20-byte hash -> 35-char padded Base58Check address (version byte + 4-byte double-SHA256 checksum). */
void b58check_address(__global const uchar *hash20, uchar out35[35]) {
	uchar payload[25];
	uchar dig[32];
	payload[0] = CHAIN_VERSION;
	for (int i = 0; i < 20; ++i) payload[1 + i] = hash20[i];
	sha256d_single(payload, 21, dig);
	for (int i = 0; i < 4; ++i) payload[21 + i] = dig[i];
	base58check_payload(payload, out35);
}

static uchar b58_lower(uchar c) { return (c >= 'A' && c <= 'Z') ? (uchar)(c + 32) : c; }

void b58_score_prefix(const uchar addr35[35], __constant const uchar *data1, uchar *score) {
	const uchar len = data1[0];
	const uchar ic = data1[1];
	uchar s = 0;
	for (uchar i = 0; i < len; ++i) {
		uchar a = addr35[2 + i];
		uchar p = data1[2 + i];
		if (ic) { if (b58_lower(a) != b58_lower(p)) break; }
		else { if (a != p) break; }
		++s;
	}
	*score = s;
}

void b58_score_suffix(const uchar addr35[35], __constant const uchar *data1, uchar *score) {
	const uchar len = data1[0];
	const uchar ic = data1[1];
	uchar s = 0;
	for (uchar i = 0; i < len; ++i) {
		uchar a = addr35[34 - i];
		uchar p = data1[2 + (len - 1 - i)];
		if (ic) { if (b58_lower(a) != b58_lower(p)) break; }
		else { if (a != p) break; }
		++s;
	}
	*score = s;
}
