# Code signing policy

**Current status** — unsigned developer preview. We intend to apply for free code signing through [SignPath.io](https://signpath.io/) with a certificate held by [SignPath Foundation](https://signpath.org/). No sponsorship, Windows certification or trust is claimed.

## Responsibilities

| Role | Maintainer |
| --- | --- |
| Committer and reviewer of external changes | [@RavenInd](https://github.com/RavenInd) |
| Proposed manual release approver | [@RavenInd](https://github.com/RavenInd) |

This is a single-maintainer project. Any additional approval roles required by the Foundation must be assigned before signing. The owner must enable MFA for source and signing accounts. Each release requires manual review. See the [privacy policy](../PRIVACY.md).

## Scope

Only the MIT-licensed source and build scripts in this repository are eligible for consideration. The same maintainer also develops a separate proprietary application that may offer premium features. No proprietary client code, updater, installer, account service or client branding may enter the signing pipeline. Approval for redistribution with a separate client must be confirmed with the Foundation.

## Proposed release procedure

1. Review the commit, workflow and provenance of the GitHub Actions build. Verify both test jobs and the exact artifact names. A pull request must never receive a signing credential.
2. If approved, submit only the two files in the MorphAudio-PE artifact for manual approval. The draft [PE configuration](../packaging/pe-signing.xml) constrains their names and version resources. Confirm these constraints in SignPath before enabling any integration.
3. Seek explicit approval for catalog signing. The [catalog configuration](../packaging/catalog-signing.xml) is a separate proposal. Validate all INF and DLL inputs and build catalogs only from those exact final bytes. Do not accept arbitrary external catalogs.
4. Re-run offline tests and verify all signatures and package membership. Stop if the publisher, file hashes or device target differ. Publish checksums for the final artifacts and update the status on the home and download pages only after approval.

No workflow in this preview signs artifacts, publishes releases or accesses signing credentials.
