# Parametros 
DATASET   = sift
K         = 50
CONSULTAS = 50
R         = 16
HILOS     = 1
ALFA      = 1
CARPETA   = res50
BENCH     = ./build_hilos/bench_cpp
LIBOMP    = $(shell brew --prefix libomp)

ifeq ($(DATASET),sift)
ARCHIVOS = --vectors sift_train.fbin --queries sift_test.fbin --neighbors sift_neighbors.ibin
METRICA ?= l2sq
else
ARCHIVOS = --vectors glove25_train.fbin --queries glove25_test.fbin --neighbors glove25_neighbors.ibin
METRICA ?= cos
endif

DATOS = $(ARCHIVOS) --metric $(METRICA) -k $(K) --cons $(CONSULTAS) --connectivity $(R) --threads $(HILOS)

ifdef VERCONSULTA
DATOS += --verConsulta $(VERCONSULTA)
EXTRA = -consulta$(VERCONSULTA)
endif
ifneq ($(HILOS),1)
EXTRA := $(EXTRA)-hilos$(HILOS)
endif

# Compilacion
configurar:
	cmake -D CMAKE_BUILD_TYPE=Release -D USEARCH_USE_OPENMP=1 -D USEARCH_BUILD_BENCH_CPP=1 \
	-D OpenMP_C_FLAGS="-Xpreprocessor -fopenmp -I$(LIBOMP)/include" -D OpenMP_C_LIB_NAMES=omp \
	-D OpenMP_CXX_FLAGS="-Xpreprocessor -fopenmp -I$(LIBOMP)/include" -D OpenMP_CXX_LIB_NAMES=omp \
	-D OpenMP_omp_LIBRARY="$(LIBOMP)/lib/libomp.dylib" -B build_hilos

compilar:
	cmake --build build_hilos --config Release --target bench_cpp

# Experimentos 
hnsw:
	echo "$(BENCH) $(DATOS) --metodo hnsw" > $(CARPETA)/$(DATASET)-R$(R)-hnsw$(EXTRA).txt
	caffeinate -i $(BENCH) $(DATOS) --metodo hnsw | tee -a $(CARPETA)/$(DATASET)-R$(R)-hnsw$(EXTRA).txt

vamana:
	echo "$(BENCH) $(DATOS) --metodo hnsw+robustprune --alfa $(ALFA)" > $(CARPETA)/$(DATASET)-R$(R)-vamana$(EXTRA).txt
	caffeinate -i $(BENCH) $(DATOS) --metodo hnsw+robustprune --alfa $(ALFA) | tee -a $(CARPETA)/$(DATASET)-R$(R)-vamana$(EXTRA).txt

li:
	echo "$(BENCH) $(DATOS) --metodo hnsw+robustprune+adaptivepruning --alfa $(ALFA)" > $(CARPETA)/$(DATASET)-R$(R)-li$(EXTRA).txt
	caffeinate -i $(BENCH) $(DATOS) --metodo hnsw+robustprune+adaptivepruning --alfa $(ALFA) | tee -a $(CARPETA)/$(DATASET)-R$(R)-li$(EXTRA).txt