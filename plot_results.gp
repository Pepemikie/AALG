# ==============================================================================
# plot_results.gp - Gráficas comparativas con ajustes de curvas
# Uso:   gnuplot plot_results.gp
# Genera las 6 gráficas del enunciado (generador x orden), dos veces:
#   *_time.png -> tiempo medio de búsqueda (µs)   (columna 3)
#   *_ob.png   -> operaciones básicas medias       (columna 4)
# Opciones (opcionales):  gnuplot -e "LOGY=1" plot_results.gp   (eje Y log)
#
# Para cada curva se ajustan tres modelos  y = a*h(n) + b  con
#   h(n) = n,  log2(n),  sqrt(n)
# y se dibuja el de menor error (FIT_STDFIT). Así el ajuste lo decide el dato
# y no una suposición previa. La tabla de errores sale por pantalla.
# ==============================================================================

if (!exists("LOGY")) LOGY = 0

set terminal pngcairo size 1050,680 enhanced font "Arial,11"
set grid linestyle 0 linecolor rgb "#dcdcdc"
set key top left box opaque font "Arial,9" spacing 1.15
set xlabel "Tamaño del diccionario (n)"
set offsets 0, 0, graph 0.22, graph 0.03
set fit quiet
set fit logfile "/dev/null"

# Estilos: 1 = lineal, 2 = binaria, 3 = autoorganizada
set style line 1 lc rgb "#1f77b4" pt 7 ps 1.2 lw 2.0
set style line 2 lc rgb "#2ca02c" pt 5 ps 1.2 lw 2.0
set style line 3 lc rgb "#d62728" pt 9 ps 1.2 lw 2.0

# Modelos candidatos
h1(x) = x
h2(x) = log(x)/log(2)
h3(x) = sqrt(x)
MODNAME = "n log_2(n) sqrt(n)"

GENS    = "uniform potential gaussian"
GENNAME = "uniforme potencial gausiano"
ORDS    = "sorted unsorted"
LABELS  = "Lineal Binaria Autoorganizada"
KEYS    = "linear binary auto"

array BA[3]
array BB[3]
array BM[3]

if (LOGY) set logscale y; else unset logscale y

do for [c=3:4] {
  if (c == 3) {
    SC = 1e6; PREFIX = "time"; YLAB = "Tiempo medio de búsqueda (µs)"
  } else {
    SC = 1;   PREFIX = "ob";   YLAB = "Operaciones básicas medias (OB)"
  }
  set ylabel YLAB

  do for [g=1:3] {
    do for [o=1:2] {
      GEN = word(GENS, g)
      ORD = word(ORDS, o)
      METHODS = (o == 1) ? "linear binary auto" : "linear auto"
      nm = (o == 1) ? 3 : 2

      set output sprintf("grafica_%d_%s_%s_%s.png", 2*(g-1)+o, word(GENNAME, g), \
                         (o == 1) ? "ordenado" : "desordenado", PREFIX)
      set title sprintf("Diccionarios %s - Generador %s", \
                        (o == 1) ? "ordenados" : "no ordenados", word(GENNAME, g))

      PL = ""
      do for [j=1:nm] {
        met  = word(METHODS, j)
        k    = (met eq "linear") ? 1 : ((met eq "binary") ? 2 : 3)
        file = sprintf("results/%s_%s_%s.dat", GEN, ORD, met)
        use  = sprintf("using 1:(column(%d)*%g)", c, SC)

        best = 1e300
        do for [m=1:3] {
          eval sprintf("ff(x) = a*h%d(x) + b", m)
          a = 1; b = 1
          eval sprintf("fit ff(x) '%s' %s via a,b", file, use)
          if (FIT_STDFIT < best) { best = FIT_STDFIT; BA[k] = a; BB[k] = b; BM[k] = m }
          print sprintf("[%s] %-9s %-8s %-6s modelo %-9s rms=%.3e", PREFIX, GEN, ORD, met, word(MODNAME, m), FIT_STDFIT)
        }

        PL = PL . sprintf("'%s' %s title '%s (datos)' with points ls %d, ", file, use, word(LABELS, k), k)
        PL = PL . sprintf("(%.10g)*h%d(x)+(%.10g) title '%s ajuste: %.2e·%s %+.2e' with lines ls %d dt 2%s", \
                          BA[k], BM[k], BB[k], word(LABELS, k), BA[k], word(MODNAME, BM[k]), BB[k], k, \
                          (j < nm) ? ", " : "")
      }
      eval "plot " . PL
    }
  }
}

unset output
