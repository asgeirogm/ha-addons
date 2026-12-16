# Upstream image only, pinned by tag AND index digest so it can never change under us.
# devlikeapro/waha:gows-arm-2026.11.1 (published 2026-12-02)
FROM devlikeapro/waha:gows-arm-2026.11.1@sha256:748ea1b7d5d58fda52f1041a6e69c9d84fd8d491fdef055086b25b683e4df720

COPY run.sh /run-ha.sh
RUN chmod +x /run-ha.sh

# Keep upstream's tini ENTRYPOINT; only swap the command.
CMD ["/run-ha.sh"]
