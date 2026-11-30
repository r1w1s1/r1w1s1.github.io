WRITING ?= ../writing

.PHONY: build preview publish clean prepare

build: prepare
	hugo --environment production --cacheDir "$(CURDIR)/.build/cache" --cleanDestinationDir

preview: prepare
	hugo server --cacheDir "$(CURDIR)/.build/cache" --bind 127.0.0.1 --port 1313 --disableLiveReload --noHTTPCache

prepare:
	sh scripts/prepare.sh "$(WRITING)"

publish:
	sh scripts/publish.sh "$(WRITING)"

clean:
	rm -rf .build public .hugo_build.lock
