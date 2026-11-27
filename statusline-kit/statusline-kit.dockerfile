# syntax=docker/dockerfile:1
# Outside ~/.claude, which the claude workload seeds at create.
FROM scratch
COPY --chmod=0755 statusline.sh /usr/share/statusline-kit/statusline.sh
