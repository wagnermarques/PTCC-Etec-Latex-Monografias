# Custom LaTeX image for this project.
#
# texlive/texlive:latest uses the FULL TeX Live scheme, so babel-portuges
# and every package used under livros/ are already present -- no 'tlmgr
# install' is needed. If a livro ever needs a package that's genuinely
# missing, prefer pinning the base image to a matching -historic tag rather
# than tlmgr-installing at build time.
#
# Pinned by digest (was texlive/texlive:latest as of 2026-07-26) so the
# build stays reproducible over time, not just across machines. To update
# deliberately: `docker pull texlive/texlive:latest`, then replace the
# digest below with the new `docker image inspect ... --format
# '{{.RepoDigests}}'` value.
FROM texlive/texlive@sha256:f69ee97de275fd4a2f0f84d7d432063e5a7f79b35512cf3e601b5b95224f3dec
