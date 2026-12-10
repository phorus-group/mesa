# Contributing guidelines

There are two main ways to contribute to the fork: submitting issues and submitting
fixes/changes/improvements via pull requests.

## Submitting issues

Submit issues [here](https://github.com/phorus-group/mesa/issues). A bug that also happens with
upstream Mesa belongs in [Mesa's issues](https://gitlab.freedesktop.org/mesa/mesa/-/issues).

* Search for existing issues to avoid reporting duplicates.
* Test it against the most recent commit of `main`. It might have been already fixed.
* Include the Vulkan or Wine log of the program and the commit of this fork it ran with.

## Submitting PRs

Submit PRs [here](https://github.com/phorus-group/mesa/pulls).

* All development is performed in the `main` branch. Base PRs against `main`.
* A merge of Mesa is one PR from `merge/<upstream tag>` to `main`. Its commit message lists each
  conflict and how it was fixed.
* A KosmicKrisp feature comes with its row in
  [conventions/03-kosmickrisp-features.md](conventions/03-kosmickrisp-features.md) and the result
  of its check.
* A fix that upstream Mesa can use is also sent to Mesa as a merge request by a person, and stays
  in `main` whatever the reply.
* Follow the conventions in [conventions/](conventions/), read in full as [AGENTS.md](AGENTS.md)
  says.

## Building

See [Building](README.md#building).

## Contacting maintainers

* If something cannot be done, is not convenient, or does not work: submit an [issue](#submitting-issues).
* @irios-phorus
