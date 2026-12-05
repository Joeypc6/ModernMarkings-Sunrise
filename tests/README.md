# Tests

- `cargo test`: unit tests of the placement helpers in `src/lib.rs`.
- `tests/ingame.sh`: the in-game suite (placement, support rules, drops, collision, recipes, stonecutter, fuel, water
  and lava, pistons, TNT, light, fire, save and reload). Start a game with the mod, `--control` and
  `--control-socket <file>` in a creative world, then:

  ```sh
  MM_SOCKET=<file> MM_GAME=<game dir> bash tests/ingame.sh <sunrise-ctl> all
  ```

  Quit, reopen the same world and run the `reload` phase to check that placed markings survived.
- `tests/extra.sh`: map colour, wall facings, chalk and the creative tab, with screenshots.
- `tests/perf.sh`: frame and tick comparison with and without placed markings.
- `tests/vm-test.sh`: starts the game under Xvfb on Linux and runs the suite; `tests/vm-ctl.py` stands in for
  `sunrise-ctl` there.

The scripts need `bash` and `python`. They print `PASS` or `FAIL` for each check; screenshots go to
`<game dir>/shots`.
