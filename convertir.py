import h5py
import numpy as np

def escribir(ruta, arr, dtype):
    arr = np.ascontiguousarray(arr, dtype=dtype)
    num, dim = arr.shape
    with open(ruta, 'wb') as out:
        out.write(np.array([num, dim], dtype=np.int32).tobytes())
        out.write(arr.tobytes())
    print('listo:', ruta, num, 'x', dim)

with h5py.File('sift-128-euclidean.hdf5', 'r') as f:
    escribir('sift_train.fbin', f['train'][:], np.float32)
    escribir('sift_test.fbin', f['test'][:], np.float32)
    escribir('sift_neighbors.ibin', f['neighbors'][:], np.uint32)