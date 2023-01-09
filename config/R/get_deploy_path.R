config <- yaml::yaml.load_file("config/config.yaml")

# nao e possivel lancar erros na funcao shell do makefile
# if(is.null(config$deploy)) {
#   stop("Para utilização do make deploy é necessário informar um caminho para
#        deploy em config.yaml")
# }
# 
# if(!dir.exists(config$deploy)) {
#   stop("Verifique caminho informado em config.yaml")
# }

# if(Sys.getenv("PATH_SCPPO") == "") {
#   stop("A variavel PATH_SCPPO nao esta definida.")
# }

write(config$deploy, file = stdout())