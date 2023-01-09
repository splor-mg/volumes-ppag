update_infra_pkgs <- function() {
  if(!"versions" %in% installed.packages()){
    cat("Instalando versions...\n")
    install.packages("versions", repos = "https://cran.r-project.org/")
  }
  
  if(packageVersion("yaml") < "2.1.13") {
    cat("Instalando pacote essencial yaml...")
    install_pkg("yaml", version = "2.1.13", remote = "cran")
  }
  
  if(packageVersion("devtools") < "1.11.1") {
    cat("Instalando pacote essencial devtools...")
    install_pkg("devtools", version = "1.11.1", remote = "cran")
  }
}


install_pkg <- function(pkg, version, remote) {
  
  switch(remote,
         cran = versions::install.versions(pkg, version),
         bitbucket = devtools::install_bitbucket(repo = paste0("dcgf/", pkg), 
                                                 ref = paste0("v", version), 
                                                 auth_user = "dcgf-admin",
                                                 password = "Receita2015"),
         stop("Não é possível instalar o pacote do remote especificado."))
}


is_pkg_installed <- function(pkg) {
  is_installed <- tryCatch(find.package(pkg),
                           error = function(e) {
                             return(NULL)
                           }) # retorna NULL para os casos em que o pacote não está instalado
  
  is_installed <- ifelse(is.null(is_installed), FALSE, TRUE)
}


need_update <- function(pkg, version) {
  if(!is_pkg_installed(pkg)) {
    return(TRUE)
  } else {
    return(package_version(version) != packageVersion(pkg))
  }
}

user_auth <- function(pkg, required_version) {
  
  if(is_pkg_installed(pkg)) {
    
    msg <- paste0("  Sua versão do pacote ", pkg, " é ", packageVersion(pkg),
                  "\n  A versão exigida é ", required_version,
                  "\n  Deseja instalar? (s/n) ") 
    cat(msg)
    
  } else {
    
    msg2 <- paste0("  O pacote ", pkg, " não está instalado. \n  
                   Deseja instalar? (s/n) " )
    cat(msg2)
  }
  
  user_input <- tolower(readLines(con="stdin", 1))
  
  ifelse(user_input == "s", TRUE, FALSE)
}