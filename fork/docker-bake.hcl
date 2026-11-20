variable "REGISTRY" {
  default = "ghcr.io/jmdrawneek"
}

variable "TAG" {
  default = "dev"
}

variable "SOURCE_URL" {
  default = "https://github.com/jmdrawneek/logr"
}

group "default" {
  targets = ["app", "pocketbase"]
}

target "_common" {
  platforms = ["linux/amd64"]
  labels = {
    "org.opencontainers.image.source" = SOURCE_URL
  }
  # Provenance and SBOM would each add an untagged package version on GHCR.
  attest = ["type=provenance,disabled=true", "type=sbom,disabled=true"]
}

target "app" {
  inherits   = ["_common"]
  context    = "."
  dockerfile = "Dockerfile"
  tags       = ["${REGISTRY}/logr:${TAG}", "${REGISTRY}/logr:main"]
}

# Built only as an input to `pocketbase`; never pushed on its own.
target "pocketbase-base" {
  inherits = ["_common"]
  context  = "pocketbase"
}

target "pocketbase" {
  inherits   = ["_common"]
  context    = "."
  dockerfile = "fork/pocketbase.Dockerfile"
  contexts   = { base = "target:pocketbase-base" }
  tags       = ["${REGISTRY}/logr-pocketbase:${TAG}", "${REGISTRY}/logr-pocketbase:main"]
}
