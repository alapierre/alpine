# Alpine Linux base image

The release workflow builds `linux/amd64`, `linux/arm64` and `linux/arm/v7`
from the official Alpine 3.25 index pinned by digest for each build. Only the
stable repositories configured by the base image are used.

## Automated releases

At 00:17, 06:17, 12:17 and 18:17 UTC the workflow checks the official image
digest, source revision and available APK upgrades on each platform of the
signed release. Sunday at 00:17 UTC always triggers a clean rebuild.
Publish the first signed `lapierre/alpine:3` before enabling the Java workflow.

Pushes to `master` and **Actions → Run workflow** on `master` force a rebuild.
Pull requests build and scan only. Scheduled checks require an existing
signed release. After a failed first deployment, fix the error and manually
run the workflow on `master`. Monitor the last successful run. GitHub may
[disable schedules in inactive public repositories](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule).

## Setup

- Enable GitHub Actions and allow the pinned GitHub, Docker and Sigstore actions.
- Set repository Actions secrets `DOCKER_USERNAME` and `DOCKER_PASSWORD`.
  Use a [Docker Hub access token](https://docs.docker.com/security/access-tokens/)
  with read and write access, preferably dedicated to CI. Docker Hub images
  must be publicly readable for the unprivileged update checks.
- Protect `master` and review workflow and script changes. The publish job
  gets a GitHub OIDC token and signs through public Sigstore. No private
  signing key or Sigstore account is required. Signing records are public.
- Optionally configure [Docker Hub tag immutability](https://docs.docker.com/docker-hub/repos/manage/hub-images/immutable-tags/)
  for `^[0-9][0-9a-z._-]*-b[0-9]+\.[0-9]+$` only. Keep the aliases mutable.

## GitHub Releases

Each successful promotion creates a [release](https://github.com/alapierre/alpine/releases)
marked as Latest.

The release uses the full Docker image tag and targets the exact build commit.
The release reason records what triggered the build for this channel.
For APK updates it lists up to five available upgrades on the first platform
with updates. A base or source change triggers a build before the APK check.
The notes also include the image and base digests, verification commands, scan
summary and links to the source and build. Assets include the OCI index and
per-platform CycloneDX SBOMs and Trivy JSON reports.

Only the GitHub release job gets `contents: write` through the built-in
`GITHUB_TOKEN`. Allow it to create version tags if repository rules restrict
tag creation. The automated Git tag has no personal GPG signature. Use Cosign
to verify the image. If release creation fails, rerun the failed release job
while the reports are still available. A matching draft can be completed.
A published release is left unchanged.

## Release checks and verification

Buildx exports an OCI archive with provenance. The workflow tests each
platform and saves a Trivy JSON report and CycloneDX SBOM as Actions
artifacts. A missing OS scan, scanner error, any CRITICAL finding or a
HIGH finding with an available fix prevents promotion. All selected builds
must pass before publishing starts.

The release job copies the tested index without rebuilding it, checks the
digest, signs the digest with Cosign and verifies the signature before
updating both `:3` and `:latest`. The release tag ends in `-b<run-id>.<attempt>`.
Use Actions for releases. Legacy Makefile push targets bypass these checks.

Optional verification with Cosign and Docker Buildx:

```bash
image=lapierre/alpine
digest=$(docker buildx imagetools inspect "$image:3" --format '{{.Manifest.Digest}}')
cosign verify --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --certificate-identity https://github.com/alapierre/alpine/.github/workflows/release.yaml@refs/heads/master \
  -a channel=3 "$image@$digest"
```

Use the verified digest in downstream builds. Pulling a tag alone does not
verify the signature or prevent replay of a previously signed image.

## Local build

`docker build --pull --no-cache -t local/alpine:3 .`
