# TODO

Agent task tracking for this repo. One entry per line:

```markdown
- [ ] **Title** `[role]` - one sentence saying what the work is. (origin)
```

`[role]` is one of `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. Sub-items and findings go in indented bullets beneath an entry. The PR that finishes an entry deletes it; git history is the record of what shipped.

GitHub Issues are the surface for external contributors. A conformance run that finds the corpus wrong rather than this port goes to `compact-encoding-test`, not here.

- [ ] **Check the whole varint form fits before writing the prefix** `[ready-for-agent]` - `UInt` and `UIntBE` write the prefix byte and advance `start` before the payload's guard runs, so an encode into a buffer `preencode` did not size leaves a stray prefix behind; checking `state.remaining >= 1 + payloadSize` once up front writes nothing on failure. Decode has the same shape: a short payload throws after `start` has moved past the prefix, where the JS reference checks the whole length first. (review of #32)
