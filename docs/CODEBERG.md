# Codeberg collaboration

GitHub remains the primary repository until the maintainers agree otherwise. Codeberg is an additional collaboration location, not a replacement for the existing GitHub releases.

## Initial import

Sign in to Codeberg and select **+ → New Migration → Git**. Enter:
- Clone URL: https://github.com/dwrean-net/dwrean-voice-studio.git
- Repository name: dwrean-voice-studio
- Visibility: Public

The source is public, so Git-only migration does not need GitHub credentials. Check the main branch, development/cross-platform and v1.0.0 tag after importing. Release assets, issue metadata and GitHub Actions are separate. If metadata is needed, use the GitHub migration option and follow the official token guidance.

## Subsequent synchronization

Codeberg does not provide automatic pull mirroring from other hosts. Use a local clone, fetch GitHub, and push selected branches and tags to Codeberg with normal fast-forward pushes. Do not use a destructive mirror push to a repository where contributors may have their own branches. Resolve divergent history through review; do not overwrite collaborators' work. No sync is active until the Codeberg repository exists and authorized credentials are configured.

Official documentation: https://docs.codeberg.org/advanced/migrating-repos/ and https://docs.codeberg.org/getting-started/faq/.
