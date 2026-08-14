#!/bin/bash

SP - 10 declare -a idiomas=("SP" "EN" "FR") Creamos un array donde guardamos todos los idiomas. #Creamos un array donde guardamos todos los idiomas.
SP - 20 readarray -d '' archivos_sh < <(find . -type f -name "*.sh" -print0) Guardamos en esta variable el número de scripts que hay  #Guardamos en esta variable el número de scripts que hay 

SP - 30 # Función para limpiar las referencias existentes en cualquier idioma del script #Función para limpiar las referencias existentes en cualquier idioma del script
limpiar_referencias() {
  local archivo=$1
  local pattern="^(${idiomas[*]} - [0-9]+)"
  local new_content=""
  while IFS= read -r linea; do
SP - 40     Eliminamos cualquier referencia previa #Eliminamos cualquier referencia previa
    if [[ $linea =~ $pattern ]]; then
      linea=$(echo "$linea" | sed "s/${pattern}//")
    fi
    new_content+="$linea"$'\n'
  done < "$archivo"
SP - 50   echo "$new_content" > "$archivo" Sobrescribimos el archivo con el contenido limpio #Sobrescribimos el archivo con el contenido limpio
}

CrearRef() {
  local idioma=$1
  
  for archivo in "${archivos_sh[@]}"; do
SP - 60     local ref_archivo="${archivo}Referencia_${idioma}.txt" Asignamos a esta variable el nombre de los archivos con las referencias #Asignamos a esta variable el nombre de los archivos con las referencias
SP - 70     if [[ -f "$ref_archivo" ]]; then Comprobamos si hay archivos ya creados, para no añadir basura #Comprobamos si hay archivos ya creados, para no añadir basura
      rm "$ref_archivo"
    fi
SP - 80     limpiar_referencias "$archivo" Limpiamos las referencias previas #Limpiamos las referencias previas
    contador=10
SP - 90     if [[ -f "$archivo" && -r "$archivo" ]]; then  Verificamos si el archivo existe y es legible #Verificamos si el archivo existe y es legible
      local new_content=""
SP - 100       while IFS= read -r linea; do Mientras leamos una línea se itera el bucle #Mientras leamos una línea se itera el bucle
SP - 110         if [[ $linea == \!/bin/bash ]]; then #\!/bin/bash ]]; then
          new_content+="$linea"$'\n'
          continue  
SP - 120         elif [[ $linea =~ ^[^*\# ]]; then # Si la línea contiene un comentario #]*\# ]]; then # Si la línea contiene un comentario
SP - 130           local codigo=$(echo "$linea" | sed 's/\(.\)/\1/') # Extraemos el código antes del comentario #./\1/') # Extraemos el código antes del comentario
SP - 140           local comentario=$(echo "$linea" | sed 's/^[^*#//') # Extraemos el comentario #]*#//') # Extraemos el comentario
SP - 150           comentario=$(echo "$comentario" | sed 's/^[[:space:]]*//') Eliminamos los espacios en blanco al principio del comentario #Eliminamos los espacios en blanco al principio del comentario
          if [[ ! -z "$comentario" ]]; then
SP - 160             echo "${idioma} - ${contador}" >> "${ref_archivo}" Metemos las referencias en los ficheros #Metemos las referencias en los ficheros
SP - 170             new_content+="${idioma} - ${contador} ${codigo} {comentario}"$'\n' # Añadimos la referencia al inicio de la línea de código #${comentario}"$'\n' # Añadimos la referencia al inicio de la línea de código
            ((contador+=10))
          else
            new_content+="$linea"$'\n'
          fi
        else
          new_content+="$linea"$'\n'
        fi
      done < "$archivo"
SP - 180       echo "$new_content" > "$archivo" Escribimos el nuevo contenido en el archivo original #Escribimos el nuevo contenido en el archivo original
    else
      echo "El archivo $archivo no existe o no se puede leer."
    fi
  done
}

ReCrearRef() {
  local archivo=$1
  local idioma=$2
  
SP - 190   local ref_archivo="${archivo}Referencia_${idioma}.txt" Asignamos a esta variable el nombre de los archivos con las referencias #Asignamos a esta variable el nombre de los archivos con las referencias
SP - 200   if [[ -f "$ref_archivo" ]]; then Comprobamos si hay archivos ya creados, para no añadir basura #Comprobamos si hay archivos ya creados, para no añadir basura
    rm "$ref_archivo"
  fi
SP - 210   limpiar_referencias "$archivo" Limpiamos las referencias previas #Limpiamos las referencias previas
  contador=10
SP - 220   if [[ -f "$archivo" && -r "$archivo" ]]; then  Verificamos si el archivo existe y es legible #Verificamos si el archivo existe y es legible
    local new_content=""
SP - 230     while IFS= read -r linea; do Mientras leamos una línea se itera el bucle #Mientras leamos una línea se itera el bucle
SP - 240       if [[ $linea == \!/bin/bash ]]; then #\!/bin/bash ]]; then
        new_content+="$linea"$'\n'
        continue  
SP - 250       elif [[ $linea =~ ^[^*\# ]]; then # Si la línea contiene un comentario #]*\# ]]; then # Si la línea contiene un comentario
SP - 260         local codigo=$(echo "$linea" | sed 's/\(.\)/\1/') # Extraemos el código antes del comentario #./\1/') # Extraemos el código antes del comentario
SP - 270         local comentario=$(echo "$linea" | sed 's/^[^*#//') # Extraemos el comentario #]*#//') # Extraemos el comentario
SP - 280         comentario=$(echo "$comentario" | sed 's/^[[:space:]]*//') Eliminamos los espacios en blanco al principio del comentario #Eliminamos los espacios en blanco al principio del comentario
        if [[ ! -z "$comentario" ]]; then
SP - 290           echo "${idioma} - ${contador}" >> "${ref_archivo}" Metemos las referencias en los ficheros #Metemos las referencias en los ficheros
SP - 300           new_content+="${idioma} - ${contador} ${codigo} {comentario}"$'\n' # Añadimos la referencia al inicio de la línea de código #${comentario}"$'\n' # Añadimos la referencia al inicio de la línea de código
          ((contador+=10))
        else
          new_content+="$linea"$'\n'
        fi
      else
        new_content+="$linea"$'\n'
      fi
    done < "$archivo"
SP - 310     echo "$new_content" > "$archivo" Escribimos el nuevo contenido en el archivo original #Escribimos el nuevo contenido en el archivo original
  else
    echo "El archivo $archivo no existe o no se puede leer."
  fi
}

ComentariosMenu() {
  local opcion=$1

  case $opcion in
    "Introducir comentarios")
SP - 320       PS3="Seleccione una opción: " El comando PS3 crea un menú  #El comando PS3 crea un menú 
SP - 330       select opcion_comentarios in "Para archivo específico" "Para todos los archivos"; do Selecciona la opción que se ha introducido #Selecciona la opción que se ha introducido
        case $opcion_comentarios in
SP - 340           "Para archivo específico") Será la opción 1 #Será la opción 1
SP - 350             select archivo in "${archivos_sh[@]}"; do Seleccionamos el archivo que ha elegido el usuario #Seleccionamos el archivo que ha elegido el usuario
SP - 360               if [[ ! -z $archivo ]]; then Comprobamos que la variable archivo no está vacía, es decir, que efectivamente está leyendo un archivo #Comprobamos que la variable archivo no está vacía, es decir, que efectivamente está leyendo un archivo
                AgregarComentarios "$archivo"
                echo "Comentarios añadidos para $archivo."
                break
              else
                echo "Opción inválida, por favor seleccione un archivo."
              fi
            done
            ;;
SP - 370           "Para todos los archivos") Y esta la opción 2 #Y esta la opción 2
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
      local new_content=""
SP - 380       while IFS= read -r linea; do Mientras leamos una línea se itera el bucle #Mientras leamos una línea se itera el bucle
        comentario=""
SP - 390         if [[ $linea == \!/bin/bash ]]; then #\!/bin/bash ]]; then
          new_content+="$linea"$'\n'
          continue  
SP - 400         elif [[ $linea =~ ^[^*\# ]]; then # Si la línea contiene un comentario #]*\# ]]; then # Si la línea contiene un comentario
SP - 410           local codigo=$(echo "$linea" | sed 's/\(.\)/\1/') # Extraemos el código antes del comentario #./\1/') # Extraemos el código antes del comentario
SP - 420           local comentario=$(echo "$linea" | sed 's/^[^*#//') # Extraemos el comentario #]*#//') # Extraemos el comentario
SP - 430           comentario=$(echo "$comentario" | sed 's/^[[:space:]]*//') Eliminamos los espacios en blanco al principio del comentario #Eliminamos los espacios en blanco al principio del comentario
          if [[ ! -z "$comentario" ]]; then
SP - 440             echo "${idioma} - ${contador} - ${comentario}" >> "${ref_archivo}" Metemos las referencias en los ficheros #Metemos las referencias en los ficheros
SP - 450             new_content+="${idioma} - ${contador} ${codigo} {comentario}"$'\n' # Añadimos la referencia al inicio de la línea de código #${comentario}"$'\n' # Añadimos la referencia al inicio de la línea de código
            ((contador+=10))
          else
            new_content+="$linea"$'\n'
          fi
        else
          new_content+="$linea"$'\n'
        fi
      done < "$archivo"
SP - 460       echo "$new_content" > "$archivo" Escribimos el nuevo contenido en el archivo original #Escribimos el nuevo contenido en el archivo original
    else
      echo "El archivo $archivo no existe o no se puede leer."
    fi
  done
}

MenuOP() {
  local opcion=$1

  case $opcion in
    1)
      PS3="Seleccione el idioma para las referencias: "
      select idioma in "${idiomas[@]}"; do
        if [[ ! -z $idioma ]]; then
          CrearRef "$idioma"
          echo "Referencias creadas en idioma $idioma."
          break
        else
          echo "Opción inválida, por favor seleccione un idioma válido."
        fi
      done
      ;;
    2)
      PS3="Seleccione una opción: "
      select opcion_re_referenciar in "Re-referenciar archivo específico" "Re-referenciar todos los archivos"; do
        case $opcion_re_referenciar in
          "Re-referenciar archivo específico")
            select archivo in "${archivos_sh[@]}"; do
              if [[ ! -z $archivo ]]; then
                PS3="Seleccione el idioma para las referencias: "
                select idioma in "${idiomas[@]}"; do
                  if [[ ! -z $idioma ]]; then
                    ReCrearRef "$archivo" "$idioma"
                    echo "Referencias para $archivo recreadas en idioma $idioma."
                    break
                  else
                    echo "Opción inválida, por favor seleccione un idioma válido."
                  fi
                done
                break
              else
                echo "Opción inválida, por favor seleccione un archivo."
              fi
            done
            ;;
          "Re-referenciar todos los archivos")
            PS3="Seleccione el idioma para las referencias: "
            select idioma in "${idiomas[@]}"; do
              if [[ ! -z $idioma ]]; then
                for archivo in "${archivos_sh[@]}"; do
                  ReCrearRef "$archivo" "$idioma"
                done
                echo "Referencias para todos los archivos recreadas en idioma $idioma."
                break
              else
                echo "Opción inválida, por favor seleccione un idioma válido."
              fi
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


