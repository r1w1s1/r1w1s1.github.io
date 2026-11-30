WRITING ?= ../writing

.PHONY: build preview clean prepare

build: prepare
	hugo --cacheDir "$(CURDIR)/.build/cache" --cleanDestinationDir

preview: prepare
	hugo server --cacheDir "$(CURDIR)/.build/cache" --bind 127.0.0.1 --port 1313 --disableLiveReload --noHTTPCache

prepare:
	sh scripts/prepare.sh "$(WRITING)"

clean:
	rm -rf .build public .hugo_build.lock
