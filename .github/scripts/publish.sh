#!/usr/bin/env bash
set -euo pipefail
source .github/scripts/registry.sh

digest="sha256:$(cat candidate/digest)"
tag=$(cat candidate/tag)
[[ $digest =~ ^sha256:[0-9a-f]{64}$ && $tag =~ ^[0-9][0-9a-z._-]+$ ]]
[[ $tag == *"-b$GITHUB_RUN_ID."* ]]
[[ $(skopeo inspect --raw oci-archive:candidate/image.tar | sha256sum) == "${digest#sha256:}  -" ]]

# Do not promote an old workflow run after master has advanced.
head=$(git ls-remote --exit-code origin refs/heads/master | cut -f1)
[[ $head == "$GITHUB_SHA" ]] || { echo "Stale workflow run"; exit 1; }

printf '%s' "$DOCKER_PASSWORD" | docker login --username "$DOCKER_USERNAME" --password-stdin
unset DOCKER_PASSWORD
trap 'docker logout' EXIT
skopeo copy --all --preserve-digests oci-archive:candidate/image.tar "docker://$IMAGE:$tag"
[[ $(digest_of "$IMAGE:$tag") == "$digest" ]]

cosign sign --yes -a "channel=$CHANNEL" "$IMAGE@$digest"
verify_release "$IMAGE@$digest" "$CHANNEL" "$GITHUB_REPOSITORY"

docker buildx imagetools create --tag "$IMAGE:$CHANNEL" --tag "$IMAGE:latest" "$IMAGE@$digest"
[[ $(digest_of "$IMAGE:$CHANNEL") == "$digest" ]]
[[ $(digest_of "$IMAGE:latest") == "$digest" ]]
echo "Published \`$IMAGE:$tag\` as \`$IMAGE:$CHANNEL\` at \`$digest\`" >> "$GITHUB_STEP_SUMMARY"
