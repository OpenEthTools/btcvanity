![Banner](./banner_repo.png)

# BTCVanity

Free Bitcoin vanity address generator that runs in your browser — and the OpenCL command-line searcher (`btcvanity.x64`) whose source lives in this repository. Type the characters you want after the leading `1` (a prefix) or at the end of the address (a suffix), start the search, and get a legacy Bitcoin address that carries them together with its WIF private key.

Everything happens **client-side**: the key is created in your browser, on your device, and never becomes visible on our side.

## Live site

**[btcvanity.io](https://www.btcvanity.io/)** — free, no account, nothing to install.

![BTCVanity generator](./img/screenshot.png)

## What it does

- **Legacy P2PKH only**: every result starts with `1`.
- **Prefix or suffix**: up to 6 Base58 characters as a prefix after the `1`, or up to 4 at the end (alphabet `1–9`, `A–Z`, `a–z` without `0`, `O`, `I` and lowercase `l`).
- **Case sensitive?** Optional switch to match uppercase letters exactly (slower).
- **WIF key export**: the private key is exported in Wallet Import Format and imports directly into Electrum, BlueWallet or Sparrow.
- **Key-to-address check**: re-derive the address from the WIF to confirm the pair matches.
- **Free allowance**: 7 free addresses per hour; a verified donation lifts the limit for 30 days in that browser.
- **No seed phrase**: one standalone key pair; nothing is sent to our servers.

## Command-line generator (OpenCL)

The repository ships the C++ / OpenCL source of `btcvanity.x64`: the same "inverse" curve search as [OpenEthTools/eth-vanity](https://github.com/OpenEthTools/eth-vanity), adapted to legacy Bitcoin P2PKH addresses — compressed public key, `HASH160 = RIPEMD160(SHA256(pubkey))`, Base58Check with version byte `0x00`.

Safety by design: the searcher never needs your private key. It starts from a seed public key (`-z`, 128 hex characters) and walks the curve from there. The final private key is `(seed private key + printed Private) mod n`.

### Build

```sh
make
```

Needs a C++ compiler and the OpenCL headers (`opencl-headers`), plus a GPU driver — or `pocl-opencl-icd` to run on the CPU.

### Run

```sh
./btcvanity.x64 --prefix Ace -z <128-hex public key>          # 1Ace… addresses
./btcvanity.x64 --prefix ace --ignore-case -z <128-hex key>   # ace, Ace, ACE, …
./btcvanity.x64 --suffix Moon -z <128-hex key>                # …Moon addresses
./btcvanity.x64 --matching dead -z <128-hex key>              # HASH160 starts with 0xdead
```

The search stops as soon as the full pattern is found:

```
  Time:     1s Score:  2 Private: 0x000072...77c1 Address: 1Ab6MmFmy2jqV3yqHvQMQQNLj9FD5orRRe
Done. Final private key = (seed private key + Private) mod n.
```

Up to 6 Base58 characters as a prefix after the `1`, or 4 as a suffix, is convenient in one session; up to 16 is supported.

### Modes

- `--prefix <Base58>` / `--suffix <Base58>` — match the Base58Check address (prefix: after the fixed leading `1`). `-C, --ignore-case` matches letters in either case.
- `--matching <hex>`, `--leading <hex>`, `--zeros`, `--letters`, `--numbers`, `--mirror`, `--leading-doubles`, `--zero-bytes`, `--range`, `--leading-range` — score the 20-byte HASH160 (hex nibble masks).
- `--benchmark` — raw hash rate.
- `-z, --publicKey` (required) — seed public key, 128 hex characters (`x || y`, big endian).
- Device tuning: `-s` skip device, `-n` no kernel cache, `-w` work size, `-W` work max, `-i` inverse size, `-I` inverse multiple.

Run `./btcvanity.x64 --help` for the full option list.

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

## License

MIT

---

*Built with 🟢 by OpenEthTools*
