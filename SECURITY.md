# Security

The kit runs in other repositories' CI with their tokens, so a weakness here is a weakness in every
project that uses it. Please report one privately with GitHub's **Report a vulnerability** button on
the Security tab, not in a public issue: what you found, how to reproduce it, and what it reaches.

How the kit guards itself: every action and scanner pinned (by commit, by checksum), read-only
tokens unless a job says otherwise, workflows linted for security weaknesses (zizmor) on every pull
request, and projects pinning the kit by commit, so a change here reaches a project only through a
pull request in that project.
