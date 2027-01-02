#!/bin/bash

cd `dirname $0`
if [ ! -f Makefile ]; then
	echo "This script must be run from the omega build directory"
	exit 1
fi

# This script is to build a Universal 2 binary
# (Apple's term for an x86_64 and arm64 binary)

unset X86_64_SDK
unset X86_64_CFLAGS
unset X86_64_MACOSX_VERSION_MIN
unset ARM64_SDK
unset ARM64_CFLAGS
unset ARM64_MACOSX_VERSION_MIN

X86_64_MACOSX_VERSION_MIN="10.15"
ARM64_MACOSX_VERSION_MIN="11.0"

echo "Building X86_64 Client/Dedicated Server"
echo "Building ARM64 Client/Dedicated Server"
echo

if [ "$1" == "" ]; then
	echo "Run script with a 'notarize' flag to perform signing and notarization."
fi

# For parallel make on multicore boxes...
SYSCTL_PATH=`command -v sysctl 2> /dev/null`
if [ -n "$SYSCTL_PATH" ]; then
	NCPU=`sysctl -n hw.ncpu`
else
	# osxcross on linux
	NCPU=`nproc`
fi

# x86_64 client and server
#if [ -d build/release-release-x86_64 ]; then
#	rm -r build/release-darwin-x86_64
#fi
(PLATFORM=darwin ARCH=x86_64 CFLAGS=$X86_64_CFLAGS MACOSX_VERSION_MIN=$X86_64_MACOSX_VERSION_MIN make -j$NCPU) || exit 1;

echo;echo

# arm64 client and server
#if [ -d build/release-release-arm64 ]; then
#	rm -r build/release-darwin-arm64
#fi
(PLATFORM=darwin ARCH=arm64 CFLAGS=$ARM64_CFLAGS MACOSX_VERSION_MIN=$ARM64_MACOSX_VERSION_MIN make -j$NCPU) || exit 1;

echo

# use the following shell script to build a universal 2 application bundle
export MACOSX_DEPLOYMENT_TARGET="10.15"
export MACOSX_DEPLOYMENT_TARGET_X86_64="$X86_64_MACOSX_VERSION_MIN"
export MACOSX_DEPLOYMENT_TARGET_ARM64="$ARM64_MACOSX_VERSION_MIN"

if [ -d build/release-darwin-universal2 ]; then
	rm -r build/release-darwin-universal2
fi
MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET_X86_64:-10.13}" "./make-macosx-app.sh" release

if [ "$1" == "notarize" ]; then
	# user-specific values
	# specify the actual values in a separate file called make-macosx-values.local

	# ****************************************************************************************
	# identity as specified in Keychain
	SIGNING_IDENTITY="Developer ID Application: Your Name (XXXXXXXXX)"

	ASC_USERNAME="your@apple.id"

	# signing password is app-specific (https://appleid.apple.com/account/manage) and stored in Keychain (as "notarize-app" in this case)
	ASC_PASSWORD="@keychain:notarize-app"

	# Apple Developer Team ID (10-character alphanumeric string)
	ASC_TEAM_ID="XXXXXXXXXX"
	# ****************************************************************************************

	source make-macosx-values.local

	# release build location
	RELEASE_LOCATION="build/release-darwin-universal2"

	# release build name
	RELEASE_BUILD="OmegA.app"

	# Pre-notarized zip file (not what is shipped)
	PRE_NOTARIZED_ZIP="omega_prenotarized.zip"

	# Post-notarized zip file (shipped)
	POST_NOTARIZED_ZIP="omega_notarized.zip"

	BUNDLE_ID="io.github.bishop-333.omega-engine"

	# allows for unsigned executable memory in hardened runtime
	# see: https://developer.apple.com/documentation/bundleresources/entitlements/com_apple_security_cs_allow-unsigned-executable-memory
	ENTITLEMENTS_FILE="misc/xcode/omega/omega.entitlements"

	# Optional entitlements file (e.g. com.apple.security.cs.allow-unsigned-executable-memory for QVM JIT)
	ENTITLEMENTS_ARGS=()
	if [ -n "${ENTITLEMENTS_FILE}" ] && [ -f "${ENTITLEMENTS_FILE}" ]; then
		ENTITLEMENTS_ARGS=(--entitlements "${ENTITLEMENTS_FILE}")
	fi

	# sign the resulting app bundle
	echo "signing..."
	codesign --force --options runtime --deep "${ENTITLEMENTS_ARGS[@]}" --sign "${SIGNING_IDENTITY}" "${RELEASE_LOCATION}/${RELEASE_BUILD}" || exit 1

	cd "${RELEASE_LOCATION}" || exit 1

	# create the zip to send to the notarization service
	echo "zipping..."
	ditto -c -k --sequesterRsrc --keepParent "${RELEASE_BUILD}" "${PRE_NOTARIZED_ZIP}" || exit 1

	echo "submitting..."
	xcrun notarytool submit "${PRE_NOTARIZED_ZIP}" \
		--apple-id "${ASC_USERNAME}" \
		--password "${ASC_PASSWORD}" \
		--team-id "${ASC_TEAM_ID}" \
		--wait || exit 1

	xcrun stapler staple "${RELEASE_BUILD}" || exit 1

	echo "notarized"
	echo "zipping notarized..."

	ditto -c -k --sequesterRsrc --keepParent "${RELEASE_BUILD}" "${POST_NOTARIZED_ZIP}" || exit 1

	echo "done. ${POST_NOTARIZED_ZIP} contains notarized ${RELEASE_BUILD} build."
fi
