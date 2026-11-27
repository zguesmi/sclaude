# syntax=docker/dockerfile:1
# Outside ~/.claude, which the claude workload seeds at create.
FROM scratch
COPY --chmod=0755 git-guardrails.sh /usr/share/git-guardrails-kit/git-guardrails.sh
