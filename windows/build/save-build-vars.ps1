git describe --tags --abbrev=1 > VERSION
git log -1 --format=%cd --date=format:'%Y-%m-%d-%H-%M' > COMMIT_DATE