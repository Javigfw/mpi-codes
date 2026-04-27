#!/bin/bash

echo "Cambiar 2048 por valor para que el secuencial dure varios segundos"  

make Bandera

echo "-----------------------------------------"
echo "Secuencial"
echo "-----------------------------------------"
time ./Bandera -r 1024  -c 1024
time ./Bandera -r 2048 -c 2048 


make

echo "-----------------------------------------"
echo "MPI -r 768 -c 1024 "
echo "-----------------------------------------"
time mpirun -np 1 ./Bandera-MPI -r 1024 -c 1024 
time mpirun -np 2 ./Bandera-MPI -r 1024 -c 1024 
time mpirun -np 4 ./Bandera-MPI -r 1024 -c 1024 

echo "-----------------------------------------"
echo "MPI -r 2000 -c 3000"
echo "-----------------------------------------"
time mpirun -np 1 ./Bandera-MPI -r 2048 -c 2048 
time mpirun -np 2 ./Bandera-MPI -r 2048 -c 2048 
time mpirun -np 4 ./Bandera-MPI -r 2048 -c 2048 

make Bandera
./Bandera -r 51200 -c 51200 -o Imagen
perf stat./Bandera -r 1024 -c 1024
perf stat./Bandera -r 51200 -c 51200
make clean
make
perf stat mpirun -np 1 ./Bandera -r 1024 -c 1024
perf stat mpirun -np 2 ./Bandera -r 1024 -c 1024
perf stat mpirun -np 4 ./Bandera -r 1024 -c 1024
perf stat mpirun -np 1 ./Bandera -r 32768 -c 32768
perf stat mpirun -np 2 ./Bandera -r 32768 -c 32768
perf stat mpirun -np 4 ./Bandera -r 32768 -c 32768
