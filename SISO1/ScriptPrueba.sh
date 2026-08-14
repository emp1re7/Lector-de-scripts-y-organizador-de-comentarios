#!/bin/bash

declare -a idiomas=("SP" "EN" "FR") #Creamos un array donde guardamos todos los idiomas.
readarray -d '' archivos_sh < <(find . -type f -name "*.sh" -print0) #Guardamos en esta variable el número de scripts que hay 

CrearRef() {
  local idioma=$1
  
  for archivo in "${archivos_sh[@]}"; do
        local ref_archivo="${archivo}Referencia_${idioma}.txt" # signamos a esta variable el nombre de los archivos con las referencias
    if [[ -f "$ref_archivo" ]]; then #Comprobamos si hay archivos ya creados, para no añadir basura
      rm "$ref_archivo"
    fi
    contador=10
    if [[ -f "$archivo" && -r "$archivo" ]]; then  # Verificamos si el archivo existe y es legible
      while IFS= read -r linea; do # Mientras leamos una línea se itera el bucle
	if [[ $linea == \#\!/bin/bash ]]; then #Quitamos la línea que contiene #!/bin/bash
          continue  
      	elif [[ $linea != \#\#* && $linea =~ \#.*[^[:space:]] ]]; then  #Quitamos las líneas que tienen espacios y que tienen más de un #
          echo "${idioma} - ${contador}" >> "${ref_archivo}"
          ((contador+=10))
        fi
      done < "$archivo"
    else
      echo "El archivo $archivo no existe o no se puede leer."
    fi
  done
}

ReCrearRef() {
  local archivo=$1
  local idioma=$2
  
  for idioma in "${idiomas[@]}"; do
    local ref_archivo="${archivo}Referencia_${idioma}.txt" 
    if [[ -f "$ref_archivo" ]]; then 
      rm "$ref_archivo"
    fi
    contador=10
    if [[ -f "$archivo" && -r "$archivo" ]]; then  
      while IFS= read -r linea; do 
	if [[ $linea == \#\!/bin/bash ]]; then
          continue  
      	elif [[ $linea != \#\#* && $linea =~ \#.*[^[:space:]] ]]; then
          echo "${idioma} - ${contador}" >> "${ref_archivo}"
          ((contador+=10))
        fi
      done < "$archivo"
    else
      echo "El archivo $archivo no existe o no se puede leer."
    fi
  done
}

ComentariosMenu() {
  local opcion=$1

  case $opcion in
    "Introducir comentarios")
      PS3="Seleccione una opción: " #El comando PS3 crea un menú en el que podemos elegir una opción mostrando un mensaje
      select opcion_comentarios in "Para archivo específico" "Para todos los archivos"; do #Seleccionamos el número que ha introducido el usuario
        case $opcion_comentarios in 
          "Para archivo específico")
            select archivo in "${archivos_sh[@]}"; do #Seleccionamos el archivo donde introducimos los comentarios
              if [[ ! -z $archivo ]]; then #Comprobamos que la variable (fichero) no está vacío
                AgregarComentarios "$archivo"
                echo "Comentarios añadidos para $archivo."
                break
              else
                echo "Opción inválida, por favor seleccione un archivo."
              fi
            done
            ;;
          "Para todos los archivos")
            for archivo in "${archivos_sh[@]}"; do
              AgregarComentarios "$archivo"
              echo "Comentarios añadidos para $archivo."
            done
            ;;
          *)
            echo "Opción inválida, por favor seleccione una opción válida."
            ;;
        esac
        break
      done
      ;;
    "Salir")
      exit 0
      ;;
    *)
      echo "Opción inválida, por favor seleccione una opción válida."
      ;;
  esac
}

AgregarComentarios() {
  local archivo=$1

  for idioma in "${idiomas[@]}"; do
    ref_archivo="${archivo}Referencia_${idioma}.txt"
    if [[ -f "$ref_archivo" && -r "$ref_archivo" ]]; then
      rm "$ref_archivo"
      contador=10
      while IFS= read -r linea; do 
        comentario=""
        if [[ $linea == \#\!/bin/bash ]]; then
          continue  
      	elif [[ $linea != \#\#* && $linea =~ \#.*[^[:space:]] ]]; then
        if [[ $linea =~ \# ]]; then # Si hay un símbolo '#' en la línea, extraemos el comentario
          comentario=$(echo "$linea" | sed 's/^.*#//')
          comentario=$(echo "$comentario" | sed 's/^[[:space:]]*//') # Eliminamos los espacios en blanco al principio
        elif [[ $linea =~ \#\!\. ]]; then # Si el comentario es adyacente a una línea de código, extraemos el comentario
          comentario=$(echo "$linea" | sed 's/^[^#]*#//')
          comentario=$(echo "$comentario" | sed 's/^[[:space:]]*//') # Eliminamos los espacios en blanco al principio
        fi
        fi
        if [[ ! -z "$comentario" ]]; then #Comprobamos que la variable comentario no está vacío, es decir, que efectivamente hay un comentario
          echo "${idioma} - ${contador} - ${comentario}" >> "${ref_archivo}"
          ((contador+=10))
        fi
      done < "$archivo"
    else
      echo "El archivo $archivo no existe o no se puede leer."
    fi
  done
}

MenuOP() {
  local opcion=$1

  case $opcion in
    1)
      for idioma in "${idiomas[@]}"; do
        CrearRef "$idioma"
      done
      echo "Referencias creadas."
      ;;
    2)
      PS3="Seleccione una opción: "
      select opcion_re_referenciar in "Re-referenciar archivo específico" "Re-referenciar todos los archivos"; do
        case $opcion_re_referenciar in
          "Re-referenciar archivo específico")
            select archivo in "${archivos_sh[@]}"; do
              if [[ ! -z $archivo ]]; then
                for idioma in "${idiomas[@]}"; do
                  ReCrearRef "$archivo" "$idioma"
                done
                echo "Referencias para $archivo recreadas."
                break
              else
                echo "Opción inválida, por favor seleccione un archivo."
              fi
            done
            ;;
          "Re-referenciar todos los archivos")
            for archivo in "${archivos_sh[@]}"; do
              for idioma in "${idiomas[@]}"; do
                ReCrearRef "$archivo" "$idioma"
              done
              echo "Referencias para $archivo recreadas."
            done
            ;;
          *)
            echo "Opción inválida, por favor seleccione una opción válida."
            ;;
        esac
        break
      done
      ;;
    3)
      read -p "Introduce la etiqueta del nuevo idioma: " idioma
      touch "${idioma}.txt"
      echo "Idioma ${idioma} creado. Ahora puedes referenciarlo."
      ;;
    4)
      select opcion_comentarios in "Introducir comentarios" "Salir"; do
        ComentariosMenu "$opcion_comentarios"
        break
      done
      ;;
    5)
      exit 0
      ;;
    *)
      echo "Opción inválida, escoge la opción 1, 2, 3, 4 o 5."
      ;;
  esac
}

while true; do
  echo -e "¿Qué deseas hacer? \n (1) Generar archivos con referencias \n (2) Re-referenciar"
  echo -e " (3) Crear nuevo idioma \n (4) Introducir comentarios en archivos de referencias \n (5) Salir" 
  read opcion

  case $opcion in
    1|2|3|4|5)
      MenuOP "$opcion"
      ;;
    *)
      echo "Opción inválida, por favor escoge una opción, ya sea 1, 2, 3, 4 o 5."
      ;;
  esac
done
