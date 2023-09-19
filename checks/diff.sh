#!/bin/bash

if [ $# -ne 1 ]; then
  echo 1>&2 "$0: please pass one argument naming the document to test"
  exit 2
elif [ $1 == "3.volume3" ]
then vol="asserted"
elif [ $1 == "2.volume_geral" ]
then vol="asserted"

else
   echo "$1 is not a valid document"
   exit 2
fi

diff pdf/aux_files/"$1".tex checks/assets/tex/"$1".tex > /dev/null 2>&1
diff_tex=$?

printf "Results:"

if [ $diff_tex -eq 0 ]
then
   printf "."
elif [ $diff_tex -eq 1 ]
then
   printf "F"
fi

diff-pdf pdf/"$1".pdf checks/assets/pdf/"$1".pdf > /dev/null 2>&1
diff_pdf=$?

if [ $diff_pdf -eq 0 ]
then
   printf "."
elif [ $diff_pdf -eq 1 ]
then
   printf "F"
fi

printf "\n"

if [ $diff_tex -eq 1 ]
then
   echo "Failure testing $1.tex"
   diff -u checks/assets/tex/"$1".tex pdf/aux_files/"$1".tex | diff-so-fancy
   echo "==================================="
fi

if [ $diff_pdf -eq 1 ]
then
   echo "Failure testing $1.pdf"
   diff-pdf -vsm --output-diff="$1"-diff.pdf pdf/"$1".pdf checks/assets/pdf/"$1".pdf
   echo "pdf diff saved at $1-diff.pdf"
fi
