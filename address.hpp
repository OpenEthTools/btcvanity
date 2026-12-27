#ifndef HPP_ADDRESS
#define HPP_ADDRESS

#include <cstdint>
#include <string>
#include "sha256.hpp"

/* Base58 alphabet (Bitcoin / TRON: no 0, O, I or lowercase l). */
inline const char * base58Alphabet() { return "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"; }

/* Base58Check: payload || first 4 bytes of SHA256(SHA256(payload)). */
inline std::string base58checkEncode(const uint8_t * payload, size_t len) {
	std::vector<uint8_t> data(payload, payload + len);
	uint8_t d1[32], d2[32];
	sha256(data.data(), data.size(), d1);
	sha256(d1, 32, d2);
	for (int i = 0; i < 4; ++i) data.push_back(d2[i]);

	size_t zeros = 0;
	while (zeros < data.size() && data[zeros] == 0) ++zeros;

	std::vector<uint8_t> digits;
	std::vector<uint8_t> num(data.begin() + zeros, data.end());
	while (!num.empty()) {
		unsigned rem = 0;
		std::vector<uint8_t> next;
		for (size_t i = 0; i < num.size(); ++i) {
			unsigned cur = (rem << 8) | num[i];
			uint8_t q = (uint8_t)(cur / 58);
			rem = cur % 58;
			if (!next.empty() || q != 0) next.push_back(q);
		}
		digits.push_back((uint8_t)rem);
		num.swap(next);
	}
	const char * alpha = base58Alphabet();
	std::string out(zeros, '1');
	for (auto it = digits.rbegin(); it != digits.rend(); ++it) out.push_back(alpha[*it]);
	return out;
}

/* 20-byte address hash -> Base58Check address for the chain version byte. */
inline std::string addressFromHash(const uint8_t hash[20]) {
	uint8_t payload[21];
	payload[0] = (uint8_t)CHAIN_VERSION;
	for (int i = 0; i < 20; ++i) payload[1 + i] = hash[i];
	return base58checkEncode(payload, 21);
}
#endif
