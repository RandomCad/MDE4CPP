# testLoader

Loads the generated test libraries (`application/test/`) and runs their [Tau](https://github.com/RandomCad/tau) tests.

## Tau submodule
Tau is the git submodule `tau/` (branch `feat/shared-library-support`). After cloning run:

    git submodule update --init src/common/testLoader/tau

`tauShared/` builds the shared `tauShared` library (owner of Tau's test registry) from it; the gradle tasks
`deliverTau` (headers -> `application/include/tau`) and `compileTauShared` are part of `gradlew install`.
