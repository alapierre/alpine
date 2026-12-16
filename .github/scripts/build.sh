#!/usr/bin/env bash
set -euo pipefail

mkdir -p candidate reports

docker buildx build --pull --no-cache --platform "$PLATFORMS" \
    --build-arg "BASE_IMAGE=$BASE" \
    --annotation "index:org.opencontainers.image.base.digest=${BASE##*@}" \
    --annotation "index:org.opencontainers.image.revision=$GITHUB_SHA" \
    --annotation "index:org.opencontainers.image.source=$GITHUB_SERVER_URL/$GITHUB_REPOSITORY" \
    --provenance=mode=max --output type=oci,dest=candidate/image.tar .

skopeo inspect --raw oci-archive:candidate/image.tar > reports/index.json
sha256sum reports/index.json | cut -d' ' -f1 > candidate/digest
alpine=
for platform in ${PLATFORMS//,/ }; do
    arch=${platform#linux/}
    variant=()
    if [[ $arch == */* ]]; then variant=(--override-variant "${arch#*/}"); fi
    name=${arch//\//-}
    image="local/check:$name"
    archive="$RUNNER_TEMP/$name.tar"
    skopeo --override-os linux --override-arch "${arch%/*}" "${variant[@]}" copy \
        oci-archive:candidate/image.tar "docker-archive:$archive:$image"
    docker load --input "$archive"
    [[ $(docker image inspect "$image" --format '{{.Architecture}}') == "${arch%/*}" ]]
    release=$(docker run --rm --network none --platform "$platform" "$image" cat /etc/alpine-release)
    [[ $release =~ ^3\.25\.[0-9]+$ && ${alpine:-$release} == "$release" ]]
    alpine=$release
    docker run --rm --network none --platform "$platform" "$image" sh -ec '
        apk info -e libtasn1 giflib libcrypto3 libssl3 zlib
    '

    bash .github/scripts/scan.sh "$archive" "$name"
done

echo "$alpine-b$GITHUB_RUN_ID.$GITHUB_RUN_ATTEMPT" > candidate/tag
cp candidate/{digest,tag} reports/
