#!/usr/bin/env bash
# Lanza las 15 combinaciones de la practica.
#   ./run_experiments.sh              -> parametros del enunciado, de uno en uno
#   MAX_JOBS=2 ./run_experiments.sh   -> en paralelo (afecta a los TIEMPOS)
# Para medir tiempos para la memoria, usa MAX_JOBS=1 (valor por defecto).
set -uo pipefail

BIN="./exercise3"
OUT_DIR="${OUT_DIR:-results}"
mkdir -p "$OUT_DIR" || exit 1

MIN_SIZE="${MIN_SIZE:-1000}"
MAX_SIZE="${MAX_SIZE:-10000}"
SIZE_INCR="${SIZE_INCR:-1000}"
N_PERMS="${N_PERMS:-100}"
N_KEYS="${N_KEYS:-10000}"
MAX_JOBS="${MAX_JOBS:-1}"

GENERATORS=("uniform" "potential" "gaussian")
ORDERS=("sorted" "unsorted")

run_case() {
    local gen="$1" ord="$2" met="$3"
    local outfile="${OUT_DIR}/${gen}_${ord}_${met}.dat"

    echo "[INICIO] gen=${gen} | order=${ord} | method=${met}"
    if "$BIN" --min-size "$MIN_SIZE" --max-size "$MAX_SIZE" \
              --size_incr "$SIZE_INCR" --n_perms "$N_PERMS" \
              --n_keys "$N_KEYS" --generator "$gen" \
              --order "$ord" --method "$met" --output "$outfile" >/dev/null
    then
        echo "[FIN]    -> $outfile"
    else
        echo "[ERROR]  gen=${gen} order=${ord} method=${met}" >&2
        return 1
    fi
}

pids=()

wait_batch() {
    local pid status=0

    for pid in "${pids[@]}"; do
        wait "$pid" || status=1
    done

    pids=()
    return "$status"
}

job_count=0
for gen in "${GENERATORS[@]}"; do
    for ord in "${ORDERS[@]}"; do
        if [[ "$ord" == "sorted" ]]; then
            methods=("linear" "binary" "auto")
        else
            methods=("linear" "auto")
        fi

        for met in "${methods[@]}"; do
            run_case "$gen" "$ord" "$met" &
            pids+=("$!")
            job_count=$((job_count + 1))

            if (( job_count >= MAX_JOBS )); then
                wait_batch || exit 1
                job_count=0
            fi
        done
    done
done

wait_batch || exit 1
echo "Terminadas las 15 ejecuciones. Resultados en ${OUT_DIR}/"