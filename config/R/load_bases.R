# para cada r_munge_file em code/munge/R
#   
#   escrever
#   
#     LOAD *
#       FROM
#     data\{nome do arquivo}.csv
#     (txt, codepage is 1252, embedded labels, delimiter is ';', msq);
#     
#     CONCATENATE 
#   
#   no code/qvw/load_bases.qvs
# 
# ao final do processo remover o último CONCATENATE

config <- yaml::yaml.load_file("config/config.yaml")
stem <- names(config$munge_base)[as.logical(config$munge_base)]

msg_prefix <- "  LOAD *\n  FROM\n  data\\"

msg_suffix <- ".csv\n  
  (txt, codepage is 1252, embedded labels, delimiter is ';', msq);
  \n  CONCATENATE\n\n"

output <- paste0(msg_prefix, stem, msg_suffix)

output[length(output)] <- gsub("CONCATENATE", "", output[length(output)])

write(output, file = "code/qvw/load_bases.qvs")



