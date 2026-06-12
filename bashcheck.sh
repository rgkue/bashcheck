#!/bin/bash

# --- ANSI Colors ---
GREEN="\033[1;92m"
RED="\033[1;91m"
YELL="\033[1;93m"
BLUE="\033[1;94m"
CYAN="\033[1;96m"
GRAY="\033[1;90m"
REST="\033[0m"
PURPLE="\033[1;95m"

# --- Logo ---
function mostrar_logo(){
    L1=$'    \033[1;93m    ____             __\033[1;94m    ________              __\033[0m'
    L2=$'    \033[1;93m   / __ )____ ______/ /_  \033[1;94m/ ____/ /_  ___  _____/ /__\033[0m'
    L3=$'    \033[1;93m  / __  / __ `/ ___/ __ \\\033[1;94m/ /   / __ \\/ _ \\/ ___/ //_/\033[0m'
    L4=$'    \033[1;93m / /_/ / /_/ (__  ) / / /\033[1;94m /___/ / / /  __/ /__/ , <\033[0m'
    L5=$'    \033[1;93m/_____/\\__,_/____/_/ /_/\033[1;94m\\____/_/ /_/\\___/\\___/_/|_|\033[0m'

    echo -e " "
    echo "$L1"
    echo "$L2"
    echo "$L3"
    echo "$L4"
    echo "$L5"
    echo -e " "
    echo -e "       ${GRAY}Versión${REST}  ${PURPLE}1.0 - Verificador de hashes en Bash${REST}"
    echo -e "       ${GRAY}Autor${REST}    ${YELL}Isaac Muñoz | @rgkue ${REST}"
    echo -e "       ${GRAY}Github${REST}   ${BLUE}https://github.com/rgkue/bashcheck${REST}"
    echo -e " "
}

# --- Manejo de Ctrl + C ---
function limpiar(){
    echo -e "${RED}\n\n[!]${REST}${YELL} Cancelando operación... ${REST}"
    exit 1
}

trap limpiar SIGINT

# --- Panatalla de ayuda ---
function mostrar_uso(){
    mostrar_logo

    echo -e " "
    echo -e "   ${GRAY}Uso:${REST}     ./bashcheck.sh ${GREEN}[opciones] [argumentos]${REST}\n"
    echo -e "   ${GRAY}Opciones:${REST}"
    echo -e "   ${CYAN}-c${REST} ${BLUE}<archivo1> <archivo2>${REST}   Comparar hashes de dos archivos"
    echo -e "   ${CYAN}-d${REST} ${BLUE}<carpeta>${REST}               Calcular hashes de una carpeta"
    echo -e "   ${CYAN}-r${REST}                         Recursivo (modificador de -d)"
    echo -e "   ${CYAN}-o${REST} ${BLUE}<archivo>${REST}               Guardar output (modificador de -d)"
    echo -e "   ${CYAN}-v${REST} ${BLUE}<archivo.sha256>${REST}        Verificar contra hashes guardados"
    echo -e "   ${CYAN}-a${REST} ${BLUE}<algoritmo>${REST}             Algoritmo de hash (default: sha256)"
    echo -e "   ${CYAN}-h${REST}                         Mostrar esta ayuda\n"
    echo -e "   ${GRAY}Algoritmos disponibles:${REST}  ${PURPLE}md5, sha1, sha224, sha256, sha384, sha512${REST}\n"
    echo -e "   ${GRAY}Ejemplos:${REST}"
    echo -e "       ${YELL}bashcheck.sh -c foto1.jpg foto2.jpg${REST}"
    echo -e "       ${YELL}bashcheck.sh -a sha512 -c archivo1 archivo2${REST}"
    echo -e "       ${YELL}bashcheck.sh -d /evidencia -r -o reporte.sha256${REST}"
    echo -e "       ${YELL}bashcheck.sh -v reporte.sha256${REST}\n"
}

# --- Resolver comando según algoritmo ---
function resolver_alg(){
    case "$ALGORITMO" in
        md5)    CMD="md5sum"    ;;
        sha1)   CMD="sha1sum"   ;;
        sha224) CMD="sha224sum" ;;
        sha256) CMD="sha256sum" ;;
        sha384) CMD="sha384sum" ;;
        sha512) CMD="sha512sum" ;;
        "")     CMD="sha256sum" ;;
        *)      echo -e "\n${RED}[!] Error.${REST} ${YELL}Algoritmo no válido: ${RED}$ALGORITMO${REST}"
                return 1 ;;
    esac
}

# --- Función comparar 2 archivos ---
function comparar_archivos(){

    resolver_alg || return 1
    local archivo1="$1"
    local archivo2="$2"
    local alg="${ALGORITMO:-sha256}"

    echo -e "\n${GREEN}================================================================${REST}"
    echo -e "   ${GRAY}Operación:${REST}  ${CYAN}Comparacion de archivos${REST}"
    echo -e "   ${GRAY}Fecha:${REST}      ${CYAN}$(date)${REST}"
    echo -e "   ${GRAY}Algoritmo:${REST}  ${CYAN}$alg${REST}"
    echo -e "${GREEN}================================================================${REST}\n"

    if [[ ! -f "$archivo1" || ! -f "$archivo2" ]]; then
        echo -e "\n${RED}[!] Error. ${REST}${YELL}Uno de los archivos no existe.${REST}"
        return 1
    fi

    local hash1=$($CMD "$archivo1" | awk '{print $1}')
    local hash2=$($CMD "$archivo2" | awk '{print $1}')

    echo -e "   ${GRAY}[+]${REST} ${BLUE}$archivo1${REST}"
    echo -e "       ${GRAY}->  ${YELL}$hash1${REST}\n"
    echo -e "   ${GRAY}[+]${REST} ${BLUE}$archivo2${REST}"
    echo -e "       ${GRAY}->  ${YELL}$hash2${REST}\n"

    echo -e "${GREEN}================================================================${REST}"

    if [[ "$hash1" == "$hash2" ]]; then
        echo -e "   ${GREEN}RESULTADO: ARCHIVOS IDENTICOS${REST}"
    else
        echo -e "   ${RED}RESULTADO: ARCHIVOS DIFERENTES${REST}"
    fi

    echo -e "${GREEN}================================================================${REST}\n"
}

# --- Función hashear 1 directorio ---
function hashear_directorio(){

    resolver_alg || return 1
    local carpeta1="$1"

    if [[ ! -d "$carpeta1" ]]; then
        echo -e "\n${RED}[!] Error.${REST} ${YELL}La carpeta ingresada no existe.${REST}"
        return 1
    fi

    if [[ "$RECURSIVO" == true ]]; then
        CMD_FIND=(find "$carpeta1" -type f)
    else
        CMD_FIND=(find "$carpeta1" -maxdepth 1 -type f)
    fi

    local fecha=$(date +%Y-%m-%d)
    local alg="${ALGORITMO:-sha256}"
    local salida="${ARCHIVO_SALIDA:-hashes_${fecha}.${alg}}"
    local count=0

    echo -e "\n${GREEN}[+]${REST} ${GRAY}Algoritmo utilizado: \t${REST}${YELL}$alg${REST}\n"

    while IFS= read -r archivo; do
        local hash=$($CMD "$archivo" | awk '{print $1}')
        echo -e "${GREEN}[+]${REST} ${BLUE}$archivo${REST}\t ${GRAY}->${REST} ${YELL}$hash${REST}"
        echo "$hash  $archivo" >> "$salida"
        ((count++))
    done < <("${CMD_FIND[@]}" | sort)

    if [[ $count -eq 0 ]]; then
        echo -e "${RED}[!] Error.${REST} ${YELL}La carpeta no contiene archivos.${REST}"
        rm -f "$salida"
        return 1
    fi

    echo -e "\n${GRAY}================================================================${REST}\n"
    echo -e "   ${GREEN}Archivos procesados:${REST} ${CYAN}$count${REST}"
    echo -e "   ${GREEN}Output guardado en:${REST}  ${CYAN}$salida${REST}"
    echo -e "\n${GRAY}================================================================${REST}"
}

# --- Función verificar archivo de hashes ---
function verificar_hashes(){
    resolver_alg || return 1
    local archivo_hashes="$1"

    if [[ ! -f "$archivo_hashes" ]]; then
        echo -e "\n${RED}[!] Error.${REST} ${YELL}El archivo de hashes a verificar no existe.${REST}"
        return 1
    fi

    local ok=0
    local fail=0

    echo -e "\n${YELL}[*] Iniciando verificación de hashes almacenados contra actuales${REST}"
    echo -e "${YELL}[*]${REST} $(date)${REST}\n"

    while IFS= read -r archivo_hasheado; do
        local hash_guardado=$(echo "$archivo_hasheado" | awk '{print $1}')
        local archivo=$(echo "$archivo_hasheado"| awk '{print $2}')
        local hash_actual=$($CMD "$archivo" 2>/dev/null | awk '{print $1}')

        if [[ "$hash_guardado" == "$hash_actual" ]]; then
            echo -e "${GREEN}[OK]${REST}        ${GRAY} -> ${REST}${BLUE}$archivo${REST}"
            ((ok++))
        else
            echo -e "${RED}[FAIL]${REST}        ${GRAY} -> ${REST}${PURPLE}$archivo${REST}\n"
            echo -e "   ${GRAY}Guardado: ${REST}${YELL}$hash_guardado${REST}"
            echo -e "   ${GRAY}Actual:   ${REST}${YELL}$hash_actual${REST}\n"
            ((fail++))
        fi
    done < "$archivo_hashes"

    local total=$((ok + fail))

    echo -e "\n${GRAY}================================================================${REST}"
    echo -e "   ${GREEN}OK:${REST}    $ok"
    echo -e "   ${RED}FAIL:${REST}  $fail"
    echo -e "   ${GRAY}Total:${REST} $total"
    echo -e "${GRAY}================================================================${REST}"
}

# --- Verificador de banderas ---
if [[ $# -eq 0 ]]; then
    mostrar_uso
    exit 1
fi

# --- Captura de parámetros ---
while getopts ":a:d:rco:hv:" opt; do
    case $opt in
        a) ALGORITMO="$OPTARG"          ;;
        d) if [[ -n "$ACCION" ]]; then
             echo -e "\n${RED}[!] Error.${REST} ${YELL}No se pueden combinar -c, -d y -v.${REST}"
             exit 1
           fi
           ACCION="directorio"
           CARPETA="$OPTARG"            ;;
        o) ARCHIVO_SALIDA="$OPTARG"     ;;
        r) RECURSIVO=true               ;;
        h) mostrar_uso                  ;;
        c) if [[ -n "$ACCION" ]]; then
             echo -e "\n${RED}[!] Error.${REST} ${YELL}No se pueden combinar -c, -d y -v.${REST}"
             exit 1
           fi
           ACCION="comparar"
           ARCHIVO1="${!OPTIND}"
           ((OPTIND++))
           ARCHIVO2="${!OPTIND}"
           ((OPTIND++))                 ;;
        v) if [[ -n "$ACCION" ]]; then
             echo -e "\n${RED}[!] Error.${REST} ${YELL}No se pueden combinar -c, -d y -v.${REST}"
             exit 1
           fi
           ACCION="verificar"
           ARCHIVO_VERIFICAR="$OPTARG"  ;;
        :) echo -e "\n${RED}[!] Error.${REST} ${YELL}La opción -$OPTARG requiere un argumento${REST}\n" ;;
        ?) echo -e "\n${RED}[!] Error.${REST} ${YELL}La opción ingresada no es válida:${REST}${RED} -$OPTARG${REST}\n";;
    esac
done

# --- Validar algoritmo si se especificó ---
if [[ -n "$ALGORITMO" ]]; then
    case "$ALGORITMO" in
        md5|sha1|sha224|sha256|sha384|sha512) ;;  # válido, no hacer nada
        *) echo -e "\n${RED}[!] Error.${REST} ${YELL}El algoritmo no es válido: ${RED}$ALGORITMO${REST}"
           echo -e "  ${GRAY}Ingresa uno de los siguientes disponibles: md5, sha1, sha224, sha256, sha384, sha512${REST}\n"
           exit 1 ;;
    esac
fi

# --- Acciones del script con parámetros recibidos ---
case "$ACCION" in
    comparar)   comparar_archivos   "$ARCHIVO1" "$ARCHIVO2" ;;
    directorio) hashear_directorio  "$CARPETA"              ;;
    verificar)  verificar_hashes    "$ARCHIVO_VERIFICAR"    ;;
esac

