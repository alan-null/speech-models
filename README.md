# Speech models

Unchanged copies of speech recognition models from [tinyasr](https://github.com/dkaraush/tinyasr), so apps can keep downloading them when the original moves or changes. This is not the official repository of tinyasr.

[models.json](models.json) lists the models with their languages, size in bytes, SHA-256 checksum and source. Each version of a model has its own release, for example `pl-cs-sk-1`, with the file `pl-cs-sk-1.tzf.gz`.

## Add a model

1. Add it to `models.json`. The source is a link with the full commit ID. A changed model gets the next version number, and the entry for the old version stays.
2. Run the workflow "Publish models" in the Actions tab. It downloads each model that has no release yet, checks its size and checksum, and publishes it.

A published version is never changed or removed, because installed apps download it.

To check the list without publishing, run `DRY_RUN=1 ./publish.sh`. It needs Bash, `curl` and `jq`.

## License and credits

The models are licensed under the [Apache License 2.0](LICENSE), like tinyasr itself.

They were trained by the author of tinyasr, primarily on [YODAS v3](https://huggingface.co/datasets/espnet/yodas3) (ESPnet, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/)). Its dataset card names the sources.
