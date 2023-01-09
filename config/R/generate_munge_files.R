config <- yaml::yaml.load_file("config/config.yaml")

# extrai nome dos arquivos que devem sofrer munge de acordo com config.yaml
stem <- names(config$munge_base)[as.logical(config$munge_base)]

files <- paste0("data/", stem, ".csv")

write(files, file = stdout())
