set positional-arguments

export PATH := env_var('HOME') + "/.blood/bin:" + env_var('PATH')

default: ci

# Install the pinned compiler, and fetch the packages of a new clone
setup:
    curl -fsSLo /tmp/blood-install.sh https://raw.githubusercontent.com/anomalyco/blood/v0.0.23/tools/install/install.sh
    sh /tmp/blood-install.sh --version 0.0.23
    blood pkg fetch

check:
    blood check

test *args:
    blood test {{args}}

ci: check test refusals

# Rubrics that must not compile, and what the compiler has to say about them
refusals:
    tools/refusals.sh

# Only our own files; without names it also reports on the http package
lint:
    blood lint *.blood examples

# The example against a fake server on this machine; needs python3 and clang, no key
e2e:
    tools/e2e.sh

# The models of the API; asks no question, but needs TYPESAFE_API_KEY
models:
    blood run models.main

# The example against the real API; needs TYPESAFE_API_KEY and costs a little
example *args:
    blood run triage.main -- "$@"

# A file with one message per line, many at once; needs TYPESAFE_API_KEY and costs a little for each line
many *args:
    blood run many.main -- "$@"

# Reviews a battery's dispatch plan; needs TYPESAFE_API_KEY and costs a little
battery:
    blood run battery.main

# What is in a picture and where; experimental, needs TYPESAFE_API_KEY and costs a little
photo *args:
    blood run photo.main -- "$@"
