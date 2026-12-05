# Proyecto final practico de EDA

Modificacion de USearch v2.26.2 (commit `f91fe5b`) para mejorar el recall de la busqueda de k vecinos mas
cercanos en HNSW. El README original de USearch esta en `README-USearch.md`.

## Metodos

1. **HNSW**: USearch sin cambios.
2. **HNSW + poda de Vamana**: en la capa 0 uso RobustPrune de Vamana con un pool de hasta 500 candidatos, y
despues hago una segunda pasada sobre todos los nodos.
3. **HNSW + poda de Vamana + poda adaptativa**: igual que el metodo 2, pero en la segunda pasada uso la poda
adaptativa de Li et al., que sube α desde 1 hasta 1.6.

La segunda pasada esta paralelizada con OpenMP.

## Archivos modificados

- `include/usearch/index.hpp`: `robustprune`, `adaptivePruning`, `podaVamanaCapa0` y `segundaPasadaNodo`, mas
cambios en `form_links_to_closest_`, `form_reverse_links_` y `search_to_insert_`.
- `include/usearch/index_dense.hpp`: `segundaPasada`, con hilos, y las funciones para activar las podas.
- `cpp/bench.cpp`: opciones `--metodo`, `--alfa`, `--cons` y `--verConsulta`, tiempos de indexado, Recall@k y
barrido de ef.
- `Makefile` y `convertir.py`: archivos nuevos.
- `res50/`: resultados del informe.

## Requisitos (macOS)

```
brew install cmake libomp
pip3 install h5py numpy
```

## Preparar los datos

```
git clone --recursive https://github.com/Anderzon-15/ProyectoFinalPractico-EDA.git
cd ProyectoFinalPractico-EDA
curl -O http://ann-benchmarks.com/sift-128-euclidean.hdf5
curl -O http://ann-benchmarks.com/glove-25-angular.hdf5
python3 convertir.py
```

`convertir.py` convierte SIFT. Para convertir GloVe, cambia en el script el nombre del `.hdf5` por
`glove-25-angular.hdf5` y el prefijo de salida `sift_` por `glove25_`.

## Compilar

```
make configurar
make compilar
```

## Ejecutar

```
make hnsw
make vamana
make li
```

Variables que se pueden cambiar:

- `DATASET`: `sift` (por defecto) o `glove`.
- `R`: conectividad M, por defecto 16. La capa 0 usa 2M vecinos.
- `HILOS`: numero de hilos, por defecto 1.
- `K` y `CONSULTAS`: vecinos y consultas, por defecto 50 y 50.
- `VERCONSULTA`: muestra los vecinos de una consulta.

Ejemplos:

```
make li DATASET=glove R=35 HILOS=10
make li VERCONSULTA=8
```

Cada corrida se guarda en `res50/` con el nombre `<dataset>-R<R>-<metodo>.txt`.

## Referencias

- Subramanya et al. DiskANN: Fast Accurate Billion-point Nearest Neighbor Search on a Single Node. NeurIPS 2019
(Vamana). https://papers.nips.cc/paper/2019/hash/09853c7fb1d3f8ee67a61b6bf4a7f8e6-Abstract.html
- Li, Yan y Lu. Fast-Convergent Proximity Graphs for Approximate Nearest Neighbor Search. Proc. ACM Manag. Data
(SIGMOD), 2026 (poda adaptativa). https://doi.org/10.1145/3786650
- ANN-Benchmarks. https://github.com/erikbern/ann-benchmarks