# foundry-setup

A beginner-friendly Foundry project: one small `Counter` contract with
tests, a deployment script, and a step-by-step guide to the Foundry toolchain
(Forge, Cast, Anvil, Chisel).

No frontend, no backend, no extra dependencies. Only `forge-std`.

---

## 1. What is Foundry?

Foundry is a toolkit for Ethereum smart contract development written in Rust.
It is fast, tests are written in Solidity, and it gives you a local blockchain
and a command-line client in one package.

| Tool     | What it does                                                                 | Typical use                              |
|----------|------------------------------------------------------------------------------|------------------------------------------|
| **Forge**  | Build, test, deploy, and manage projects                                   | `forge build`, `forge test`, `forge script` |
| **Cast**   | Command-line client for talking to any EVM chain (read, write, decode)     | `cast call`, `cast send`, `cast wallet`  |
| **Anvil**  | Local Ethereum node for development, with pre-funded test accounts         | `anvil` (keeps running on port 8545)     |
| **Chisel** | Interactive Solidity REPL for trying expressions and snippets              | `chisel`                                 |

Solidity itself (the `solc` compiler) is downloaded automatically by Foundry
at the version pinned in `foundry.toml`.

---

## 2. Installation

### Windows (via WSL Ubuntu)

Foundry does not run natively on Windows. Use WSL 2 with Ubuntu.

1. Open **PowerShell as Administrator** and run:
   ```powershell
   wsl --install -d Ubuntu
   ```
   Restart when asked, then finish the Ubuntu user setup.
2. Inside Ubuntu, update packages and install basics:
   ```bash
   sudo apt update && sudo apt install -y curl git build-essential
   ```
3. Install `foundryup` and then the toolchain:
   ```bash
   curl -L https://foundry.paradigm.xyz | bash
   source ~/.bashrc      # or open a new Ubuntu terminal
   foundryup
   ```
4. Verify:
   ```bash
   forge --version && cast --version && anvil --version && chisel --version
   ```
5. For VS Code: install the **WSL** extension, then run `code .` from inside your
   project folder in Ubuntu. Install the **Solidity** extension (by Nomic Foundation)
   inside the WSL remote.

Keep your project inside the Linux filesystem (for example `~/projects`), not
under `/mnt/c/`. Builds are much slower across the Windows boundary.

### Linux (Ubuntu / Debian / similar)

```bash
sudo apt update && sudo apt install -y curl git build-essential
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc      # or ~/.zshrc on zsh
foundryup
forge --version && cast --version && anvil --version && chisel --version
```

### macOS (for reference)

```bash
curl -L https://foundry.paradigm.xyz | bash
source ~/.zshrc
foundryup
```

---

## 3. Project layout

Created with `forge init foundry-setup`. Purpose of each part:

| Path           | Purpose |
|----------------|---------|
| `src/`         | Your production contracts (`Counter.sol`). |
| `test/`        | Solidity tests ending in `.t.sol`, run by `forge test`. |
| `script/`      | Deployment and interaction scripts ending in `.s.sol`, run by `forge script`. |
| `lib/`         | Dependencies installed as git submodules or copies. Here: `lib/forge-std`. |
| `foundry.toml` | Project configuration: compiler version, folders, optimizer, formatter. |
| `out/`         | Generated build artifacts (ABI and bytecode). Created by `forge build`. Git-ignored. |
| `cache/`       | Build cache. Git-ignored. |
| `.env`         | Your local secrets. Never commit. Use `.env.example` as the template. |

---

## 4. Quick start

```bash
cd foundry-setup
forge build          # compile
forge test -vvv      # run all tests with traces
```

### Dependencies

This project depends on `forge-std`. If `lib/forge-std` is missing, install it:

```bash
forge install foundry-rs/forge-std --no-commit
```

---

## 5. The contract: `src/Counter.sol`

- `uint256 public number`, which also gives you a `number()` getter.
- `constructor(uint256 initialNumber)`.
- `setNumber(uint256)`, which reverts with `ValueUnchanged` if the value does not change.
- `increment()`, which reverts with `CounterOverflow` at `type(uint256).max`.
- `decrement()`, which reverts with `CounterUnderflow` at zero.
- Events: `NumberSet`, `Incremented`, `Decremented`.

---

## 6. Build and test

```bash
forge build                     # compile everything in src/, test/, script/
forge test                      # run tests
forge test -vvv                 # show logs and revert traces
forge test --match-test Decrement -vvvv   # run a subset with full traces
forge fmt                       # format Solidity to the rules in [fmt]
forge fmt --check               # check formatting without changing files (useful in CI)
forge snapshot                  # record gas usage into .gas-snapshot
```

---

## 7. Local deployment with Anvil

Open **two terminals**.

**Terminal 1: start a local chain**
```bash
anvil
```
Anvil prints 10 funded accounts with private keys. These are **public test keys**
for local development only. They hold no real value and must never be used on a
real network.

Anvil listens on `http://127.0.0.1:8545` and has chain ID `31337`.

**Terminal 2: deploy**

Load the RPC URL and key from `.env` (create it first):
```bash
cp .env.example .env
set -a; source .env; set +a

forge script script/Counter.s.sol:DeployCounter \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast
```

Without `--broadcast`, Forge only simulates the deployment. Adding it sends real
transactions to the node. The contract address is printed and also saved under
`broadcast/`.

To deploy with a non-zero starting number:
```bash
INITIAL_NUMBER=10 forge script script/Counter.s.sol:DeployCounter \
  --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast
```

### Safe key handling

- Keys are never written into `.sol` files.
- Prefer an encrypted keystore over raw keys:
  ```bash
  cast wallet import anvil-dev --private-key $PRIVATE_KEY   # asks for a password
  forge script script/Counter.s.sol:DeployCounter --rpc-url $RPC_URL --account anvil-dev --broadcast
  ```
- `.env` is git-ignored. Never commit it.

---

## 8. Contract interaction with Cast

Assume the deployed address is `$CONTRACT` (copy it from the deploy output):

```bash
export CONTRACT=0xYourDeployedAddress
```

1. **Confirm the node**
   ```bash
   cast chain-id --rpc-url $RPC_URL        # prints 31337
   ```
2. **Read state** (free, no transaction):
   ```bash
   cast call $CONTRACT "number()(uint256)" --rpc-url $RPC_URL
   ```
3. **Send a transaction** (costs gas, changes state):
   ```bash
   cast send $CONTRACT "increment()" --rpc-url $RPC_URL --private-key $PRIVATE_KEY
   ```
4. **Verify the update:**
   ```bash
   cast call $CONTRACT "number()(uint256)" --rpc-url $RPC_URL   # now 1
   ```
5. **Other examples:**
   ```bash
   cast send $CONTRACT "setNumber(uint256)" 42 --rpc-url $RPC_URL --private-key $PRIVATE_KEY
   cast send $CONTRACT "decrement()" --rpc-url $RPC_URL --private-key $PRIVATE_KEY
   cast wallet address --private-key $PRIVATE_KEY   # derive the address from the key
   ```

`cast call` is a read and does not change state. `cast send` is a write, is
mined into a block, and produces a receipt.

---

## 9. Command reference

| Command | Purpose |
|---------|---------|
| `forge --version` | Show Forge version. |
| `cast --version` | Show Cast version. |
| `anvil --version` | Show Anvil version. |
| `chisel --version` | Show Chisel version. |
| `forge init <dir>` | Create a new project. |
| `forge build` | Compile contracts. |
| `forge test -vvv` | Run tests with logs and traces. |
| `forge fmt` | Format Solidity code. |
| `forge snapshot` | Record gas usage. |
| `forge script <file>:<Contract>` | Run a deployment or interaction script. |
| `anvil` | Start a local node. |
| `cast chain-id` | Show the chain ID. |
| `cast call` | Read contract state (no transaction). |
| `cast send` | Send a transaction. |
| `cast wallet address` | Show the address for a key. |

Chisel: run `chisel`, then type `uint256 x = 2 + 3;` and `x` to inspect values.
Type `!help` for commands.

---

## 10. Common errors and troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `forge: command not found` | PATH not updated after install | Run `source ~/.bashrc` (or `~/.zshrc`) or open a new terminal. |
| `foundryup: command not found` | Installer did not finish | Re-run `curl -L https://foundry.paradigm.xyz \| bash`, then `source` your rc file. |
| `Compiler run failed` / cannot download solc | No network or proxy blocking downloads | Check connectivity. Retry `forge build`. Or set `solc` to a locally installed version. |
| `Source "forge-std/Test.sol" not found` | `lib/forge-std` missing | Run `forge install foundry-rs/forge-std --no-commit`. |
| `Member "x" not found` or `Identifier not found` | Typo or wrong import path | Check spelling and `../src/Counter.sol` paths in tests. |
| `Error: Compiler version mismatch` | Pragma and `solc` in `foundry.toml` disagree | Keep `pragma solidity 0.8.24;` matching `solc = "0.8.24"`. |
| `connection refused` on `127.0.0.1:8545` | Anvil is not running | Start `anvil` in another terminal. |
| `insufficient funds for gas` | Using a key with no balance | Use an Anvil key, or check the balance with `cast balance <addr> --rpc-url $RPC_URL`. |
| `Nonce too low` after restarting Anvil | Anvil state was reset but a stale `broadcast/` nonce remains | Delete `broadcast/`, or restart Anvil with `anvil --reset`, then deploy again. |
| `Permission denied` on `.env` or the project folder | File created as root or on a Windows drive | Keep the project in the Linux home directory and check `ls -l`. |
| Very slow builds in WSL | Project under `/mnt/c/` | Move the project to `~/projects`. |
| VS Code shows Solidity errors but `forge build` passes | Language server does not see `remappings` or `lib/` | Run `forge remappings > remappings.txt` and reload the window. |
| `forge fmt` changes many files | Formatter rules differ from existing code | Commit first, then run `forge fmt` once. |
| Tests fail after editing `Counter.sol` | Test expectations no longer match behavior | Read the trace from `forge test -vvvv --match-test <name>`. |

Tip: when stuck, add more verbosity (`-vvvv`) to any Forge command.
It shows call traces, reverts, and emitted events.

---

## 11. Verification status

| Check | Status |
|-------|--------|
| Project files created and structured | Done |
| `forge fmt` | Pending: run `forge fmt --check` locally |
| `forge build` | Pending: run locally |
| `forge test -vvv` | Pending: run locally |
| `anvil` starts and `cast chain-id` returns `31337` | Pending: run locally |

The authoring environment did not include Foundry, so these commands were
not executed here. Run them on your machine and the results should match the
steps above.

---

## License

MIT. See `LICENSE`.
