source("config/R/helper.R")

update_infra_pkgs() # instala pacotes yaml e devtools que permitem restante do fluxo

config <- yaml::yaml.load_file("config/config.yaml")

required_versions <- lapply(config$pkgs, `[[`, "version")

# vetor com TRUE/FALSE informando se o pacote precisa ser atualizado
update_pkg <- Map(need_update, 
                  names(config$pkgs), 
                  required_versions)

update_pkg <- names(update_pkg[update_pkg==TRUE])

# instala os pacotes que estao desatualizados que foram autorizadas pelo usuario
invisible(lapply(update_pkg, function(pkg) {
  if(user_auth(pkg, required_versions[[pkg]])) {
    cat(paste0("  Instalando pacote ", pkg, "...\n"))
    install_pkg(pkg, # ? preciso dar detach nos pacotes antes de instalar??  
                config$pkgs[[pkg]]$version,
                config$pkgs[[pkg]]$remote)
  }      
  if(need_update(pkg, config$pkgs[[pkg]]$version)) {
    cat(paste0("  Instale a versão ",config$pkgs[[pkg]]$version ," do pacote ", 
               pkg," para prosseguir.\n"))
    stop()
  }
}))