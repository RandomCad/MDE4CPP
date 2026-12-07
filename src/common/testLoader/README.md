# testLoader

Loads the generated test libraries (`application/test/`) and runs their [Tau](https://github.com/RandomCad/tau) tests.

## Tau submodule
Tau is the git submodule `tau/` (branch `feat/shared-library-support`). After cloning run:

    git submodule update --init src/common/testLoader/tau

`tauShared/` builds the shared `tauShared` library (owner of Tau's test registry) from it; the gradle tasks
`deliverTau` (headers -> `application/include/tau`) and `compileTauShared` are part of `gradlew install`.

## Test loader
`TestLoader` (model `model/testLoader.ecore`, application `App_testLoader`) loads the shared `tauShared` library and
all test libraries (`[lib]<package>Test[d].<ext>`, generated for `testApplication` models) from a folder and runs all
tests in one Tau run.

    gradlew buildTestLoader                       # generate + compile the loader and tauShared
    gradlew buildEcoreTestSuite                   # (in src/examples/ecoreExamples) build the test libraries
    application/bin/App_testLoaderd [<test folder>] [--filter=<tau filter>] [--no-color]

* default folder: `$MDE4CPP_HOME/application/test`
* the exit code is the number of failed tests
* the loader resolves `tauMain` from `libtauShared` at runtime; the test libraries find the same instance by name
* in the examples build `gradlew runEcoreTestSuite` builds the test suite and runs the loader on it
