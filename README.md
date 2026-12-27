# BTCVanity

![BTCVanity — Bitcoin Vanity Address Generator](assets/banner.png)

Free Bitcoin vanity address generator that runs in your browser. Type the characters you want after the leading `1` (a prefix) or at the end of the address (a suffix), start the search, and get a legacy Bitcoin address that carries them together with its WIF private key.

Everything happens **client-side**: the key is created in your browser, on your device, and never becomes visible on our side.

## Live site

**[btcvanity.io](https://www.btcvanity.io/)** — free, no account, nothing to install.

![BTCVanity generator](assets/screenshot.png)

## What it does

- **Legacy P2PKH only**: every result starts with `1`.
- **Prefix or suffix**: up to 6 Base58 characters as a prefix after the `1`, or up to 4 at the end (alphabet `1–9`, `A–Z`, `a–z` without `0`, `O`, `I` and lowercase `l`).
- **Case sensitive?** Optional switch to match uppercase letters exactly (slower).
- **WIF key export**: the private key is exported in Wallet Import Format and imports directly into Electrum, BlueWallet or Sparrow.
- **Key-to-address check**: re-derive the address from the WIF to confirm the pair matches.
- **Free allowance**: 7 free addresses per hour; a verified donation lifts the limit for 30 days in that browser.
- **No seed phrase**: one standalone key pair; nothing is sent to our servers.

## Links

- [Bitcoin vanity guide](https://www.btcvanity.io/guide)
- [FAQ](https://www.btcvanity.io/faq)
- [Import a WIF key](https://www.btcvanity.io/import-wallet)
- [Bitcoin address tools](https://www.btcvanity.io/tools)
- [Bitcoin address format](https://www.btcvanity.io/bitcoin-address-format)
- [Blog](https://www.btcvanity.io/blog)
- [llms.txt](https://www.btcvanity.io/llms.txt)

## Notes

- Legacy P2PKH addresses only (starting with `1`). The prefix/suffix controls do not select P2SH (`3`), native SegWit (`bc1q…`) or Taproot (`bc1p…`).
- Independent tool, not affiliated with Bitcoin.org, Bitcoin Core, Electrum or BlueWallet.
