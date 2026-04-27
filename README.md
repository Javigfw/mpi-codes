# Programación Paralela con MPI

Implementación paralela en C utilizando **MPI** (Message Passing Interface), un estándar para la programación paralela con memoria distribuida. Los procesos se ejecutan de forma independiente y se comunican exclusivamente mediante el envío explícito de mensajes.

> Desarrollado por **Javier González Fortes** y **Jose Victoria González** — Universidad de Almería, Departamento de Informática.

---

## ¿Qué es MPI?

MPI permite el paralelismo entre múltiples procesos, cada uno con su propio espacio de memoria privado. Los procesos se coordinan enviando y recibiendo mensajes. Este modelo escala más allá de una sola máquina y es el estándar para clústeres de HPC (Computación de Alto Rendimiento).

Conceptos clave utilizados en este proyecto:

- `MPI_Init` / `MPI_Finalize` — inicializar y finalizar el entorno MPI  
- `MPI_Bcast` — difundir parámetros compartidos desde el maestro a todos los trabajadores  
- `MPI_Send` / `MPI_Recv` — comunicación punto a punto entre procesos  
- `MPI_Iprobe` — comprobación no bloqueante de mensajes entrantes (usado en la Opción 2)  
- Patrón maestro-trabajador — balanceo dinámico de carga entre procesos  

---

## Requisitos

- GCC  
- OpenMPI o MPICH (`mpicc`, `mpirun`)  

```bash
# Verificar que MPI está disponible
mpicc --version
mpirun --version
```

---

## Compilación

```bash
make              # Compilar solo la versión paralela
make all          # Compilar versiones secuencial y paralela
make clean        # Eliminar binarios y archivos objeto
```

---

## Uso

```bash
mpirun -np <N> ./program [options]
./program -h    # Mostrar parámetros disponibles (secuencial)
```

Ejecutar el script completo de benchmark (línea base secuencial + paralelo con 1, 2, 4 procesos):

```bash
bash Run.sh
```

---

## Estrategia de paralelización

### Patrón maestro-trabajador

El trabajo se divide en unidades independientes. El proceso maestro (rank 0) distribuye las unidades dinámicamente a los procesos trabajadores (rank > 0), recopila los resultados a medida que llegan y ensambla la salida final.

```
Maestro (rank 0)                  Trabajadores (rank 1..N)
──────────────────                ─────────────────────────
Difundir parámetros ───────────►  Recibir parámetros
Enviar unidad de trabajo ─────►  Procesar unidad
Recibir resultado      ◄───────  Enviar resultado
Enviar siguiente unidad ─────►  ...
...
Ensamblar salida
```

Este enfoque proporciona **balanceo dinámico de carga**: los trabajadores con unidades más ligeras terminan antes y reciben más trabajo, evitando tiempos muertos cuando el coste computacional por unidad no es uniforme.

### Opción 2: el maestro también calcula

En la versión avanzada, el maestro utiliza `MPI_Iprobe` (sondeo no bloqueante) para comprobar mensajes entrantes sin bloquearse. Cuando no hay mensajes pendientes, el maestro procesa unidades de trabajo por sí mismo, aprovechando al máximo todos los núcleos disponibles.

---

## Estructura del proyecto

```
.
├── program.c          # Implementación secuencial de referencia
├── program-MPI.c      # Implementación paralela con MPI
├── argshand.c / .h    # Procesamiento de argumentos de línea de comandos
├── getmem.c / .h      # Utilidades de asignación de memoria
├── utils.c / .h       # Funciones auxiliares
├── makefile           # Sistema de compilación
└── Run.sh             # Script de benchmark
```

---


## Notas

- El número mínimo de procesos MPI es 2 (1 maestro + 1 trabajador) para la Opción 1  
- La Opción 2 funciona correctamente con `-np 1` (el maestro gestiona todo)  
- Desactiva la salida gráfica (`-o`) al hacer benchmarks — el I/O de archivos domina  
- Usa `time mpirun ...` para medir el tiempo real de ejecución  
