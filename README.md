# BashCheck - Verificador de hashes en Linux

BashCheck es una herramienta de línea de comandos para verificación y comparación de hashes en Bash.
Esta diseñada como un pequeño pasatiempo para uso en análisis forense, verificación de integridad de archivos y la fácil exportación de firmas digitales en auditorías.

Sinceramente, no sé que tan confiable sea esta herramienta, si la llegas a usar me encantaría saber tu opínio/feedback sobre ella y su mejora :)

---

## Requisitos

- Linux (opcional) 

---

## Instalación

```
git clone https://github.com/rgkue/bashcheck.git
cd bashcheck
chmod +x bashcheck.sh
```

## Uso

```
./bashcheck.sh -h

        ____             __    ________              __
       / __ )____ ______/ /_  / ____/ /_  ___  _____/ /__
      / __  / __ `/ ___/ __ \/ /   / __ \/ _ \/ ___/ //_/
     / /_/ / /_/ (__  ) / / / /___/ / / /  __/ /__/ , <
    /_____/\__,_/____/_/ /_/\____/_/ /_/\___/\___/_/|_|

       Versión  1.0 - Verificador de hashes en Bash
       Autor    Isaac Muñoz | @rgkue
       Github   https://github.com/rgkue/bashcheck


   Uso:     ./bashcheck.sh [opciones] [argumentos]

   Opciones:
   -c <archivo1> <archivo2>   Comparar hashes de dos archivos
   -d <carpeta>               Calcular hashes de una carpeta
   -r                         Recursivo (modificador de -d)
   -o <archivo>               Guardar output (modificador de -d)
   -v <archivo.sha256>        Verificar contra hashes guardados
   -a <algoritmo>             Algoritmo de hash (default: sha256)
   -h                         Mostrar esta ayuda

   Algoritmos disponibles:  md5, sha1, sha224, sha256, sha384, sha512

   Ejemplos:
       bashcheck.sh -c foto1.jpg foto2.jpg
       bashcheck.sh -a sha512 -c archivo1 archivo2
       bashcheck.sh -d /evidencia -r -o reporte.sha256
       bashcheck.sh -v reporte.sha256
```

---

## Casos de uso

### Comparar dos archivos
```./bashcheck.sh -c archivo1.txt archivo2.txt```
```./bashcheck.sh -a md5 -c imagen.iso imagen_backup.iso```

### Hashear una carpeta completa
```./bashcheck.sh -d /ruta/carpeta```
```./bashcheck.sh -d /ruta/carpeta -r```
```./bashcheck.sh -d /ruta/carpeta -o reporte.sha256```
```./bashcheck.sh -a sha512 -d /evidencia -r -o evidencia.sha512```

### Verificar integridad de archivos
# Paso 1 - generar hashes iniciales
```./bashcheck.sh -d /evidencia -o hashes_iniciales.sha256```

# Paso 2 - verificar en cualquier momento posterior
```./bashcheck.sh -v hashes_iniciales.sha256```

---

## Caso forense

BashCheck genera archivos de hashes en formato estándar compatible con
herramientas forenses como sha256sum, Autopsy y FTK:

<hash>  <ruta/archivo>

Este formato permite verificar la cadena de custodia de evidencia digital
y detectar modificaciones no autorizadas en archivos.

---

## Autor

Isaac Muñoz | @rgkue
https://rgkue.github.io/

---

Espero te guste esta herramienta. Con amor, rgkue. 
Happy Hacking! :D

