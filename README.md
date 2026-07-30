# compile-mode.vim

An Emacs-style compilation mode for Vim 9, written in Vim9script.

This repository is currently in its test-first phase. It contains a Vim9 port
of the `compile-mode.nvim` behavioral test suite, but no plugin implementation
yet. The behavioral suite is therefore intentionally red.

## Tests

The tests use Vim's native assertions and require no test framework.

```sh
make test-compile
make test
```

`make test-compile` verifies that all 46 tests are registered and that the
Vim9 test modules compile. `make test` runs the behavioral suite and will fail
until the plugin is implemented.
