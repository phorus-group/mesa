# Sending changes upstream

## Rules

- A person sends each KosmicKrisp change to Mesa's GitLab as a merge request. Mesa's `AGENTS.md`
  says agents do not create merge requests or post comments there.
- The merge request has the Vulkan conformance results that `docs/drivers/kosmickrisp.rst` asks
  for, on macOS 26 and macOS 27, with an M1 or M2 first.
- A copied commit is sent by its author or with its author's agreement, with the author line kept.
- The change stays in `main` whatever the reply. When Mesa takes it, the next merge of Mesa takes
  the upstream version and drops the copy.
