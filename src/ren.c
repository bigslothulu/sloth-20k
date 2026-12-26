/* shader identifier search scored by the compressor's fast model */
#define _DEFAULT_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#include <pthread.h>
#include <time.h>

struct Par { uint8_t m[33]; float d, lr, w0; uint32_t mul; };

static double fast2(const struct Par *P, uint8_t *tab, const uint8_t *in, size_t a, size_t b) {
  memset(tab, 0, 2u<<24); double bits = 0; float lg[256]; for (int i=0;i<256;i++) lg[i]=logf(i+P->d);
  float *W = calloc(768*16, sizeof(float)); float lr=P->lr/4096.f;
  uint64_t hist = 0; for (size_t p = a-8; p<a; p++) hist = hist<<8|in[p];
  const uint8_t *mk = P->m + 17;
  for (size_t pos=a; pos<b; pos++) { uint32_t hb[16];
    for (int i=0;i<16;i++) { uint32_t h=0x500000+i*4096+65536; uint64_t s=hist; for (int m=mk[i];m;m>>=1,s>>=8) if(m&1){h=(h^(uint8_t)s)*P->mul;h=h<<9|h>>23;} hb[i]=h; }
    uint32_t c=1; float *w1=&W[(uint8_t)hist*16],*w3=&W[(512+(uint8_t)(hist>>8))*16];
    for (int k=7;k>=0;k--) { int bit=in[pos]>>k&1; float *w2=&W[(256+c)*16],x[16],S=0; uint8_t *s[16];
      for (int i=0;i<16;i++){ s[i]=tab+((hb[i]^c^256)*P->mul>>8)*2; x[i]=lg[s[i][1]]-lg[s[i][0]]; }
      for (int i=0;i<16;i++) S+=(w1[i]+w2[i]+w3[i]+P->w0)*x[i];
      float p=1/(1+expf(-S)); p=p<1e-8f?1e-8f:p; float q=bit?p:1-p; if(q<1e-8f)q=1e-8f; bits-=log2f(q); float e=(bit-p)*lr;
      for (int i=0;i<16;i++){ w1[i]+=e*x[i]; w2[i]+=e*x[i]; w3[i]+=e*x[i]; }
      for (int i=0;i<16;i++){ uint8_t *A=&s[i][bit],*o=&s[i][!bit]; if(*A<255)(*A)++; if(*o>2)*o=2+(*o>>3); }
      c=c*2+bit; }
    hist=hist<<8|in[pos]; }
  free(W);
  return bits/8;
}

struct Id { int p, f, fix, cnt; char n[64]; };
struct Tk { int id, len; char *t; };
static struct Id *I; static int ni, nt;
static struct Tk *K;
static char *pre; static size_t pre_n;
static struct Par P;
static uint8_t *T_[8];

static char *build(char **N, size_t *outn) {
  size_t n = pre_n;
  for (int i = 0; i < nt; i++) n += K[i].id < 0 ? (size_t)K[i].len : strlen(N[K[i].id]);
  char *o = malloc(n + 1); size_t p = 0;
  memcpy(o, pre, pre_n); p = pre_n;
  for (int i = 0; i < nt; i++) {
    if (K[i].id < 0) { memcpy(o+p, K[i].t, K[i].len); p += K[i].len; }
    else { size_t L = strlen(N[K[i].id]); memcpy(o+p, N[K[i].id], L); p += L; }
  }
  o[p] = 0; if (outn) *outn = p; return o;
}

static int confl(int a, int b) {
  struct Id *x = &I[a], *y = &I[b]; if (a == b) return 0;
  int gx = x->f < 0, gy = y->f < 0;
  if (gx && gy) return x->p == 0 || y->p == 0 || x->p == y->p;
  if (gx) return x->p == 0 || x->p == y->p;
  if (gy) return y->p == 0 || y->p == x->p;
  return x->p == y->p && x->f == y->f;
}

static int *W; static int Wn;
static int propose(char **N, char **n) {
  for (int i = 0; i < ni; i++) { n[i] = N[i]; }
  int m = 1 + (rand() % 4 == 0);
  while (m--) {
    int i = W[rand() % Wn];
    char c[4] = {0};
    if (rand() % 10 < 8) { strncpy(c, N[W[rand() % Wn]], 3); }
    else {
      const char *A = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
      c[0] = A[rand() % 52]; if (rand() % 3 == 0) c[1] = A[rand() % 26];
    }
    if (!strcmp(c, n[i]) || !strcmp(c, "if") || !strcmp(c, "in") || !strcmp(c, "do")) return 0;
    int j = -1, cn = 0;
    for (int q = 0; q < ni; q++) if (!strcmp(n[q], c) && confl(i, q)) { j = q; cn++; }
    if (cn > 1) return 0;
    if (cn == 1) {
      if (I[j].fix) return 0;
      for (int q = 0; q < ni; q++) if (q != i && !strcmp(n[q], n[i]) && confl(j, q)) return 0;
      n[j] = n[i];
    }
    n[i] = strdup(c);
  }
  return 1;
}

struct EvJob { char **n; int t; double r; };
static void *ev_th(void *arg) {
  struct EvJob *j = arg; size_t n; char *s = build(j->n, &n);
  j->r = fast2(&P, T_[j->t], (const uint8_t *)s, 8, n); free(s); return 0;
}

int main(int c, char **v) { /* ren SECONDS SEED THREADS */
  FILE *f = fopen("cm.par", "rb"); if (fread(&P, sizeof P, 1, f) != 1) return 1; fclose(f);
  f = fopen("a.elf", "rb"); uint8_t *e = malloc(1 << 22); size_t en = fread(e, 1, 1 << 22, f); fclose(f);
  f = fopen("ren.in", "rb"); if (fscanf(f, "%d %d", &ni, &nt) != 2) return 1;
  I = calloc(ni, sizeof *I);
  char nm[64];
  for (int i = 0; i < ni; i++) { int fx; if (fscanf(f, "%d %d %63s %d", &I[i].p, &I[i].f, nm, &fx) != 4) return 1; memcpy(I[i].n, nm, 64); I[i].n[63] = 0; I[i].fix = fx; }
  fgetc(f);
  K = calloc(nt, sizeof *K);
  for (int i = 0; i < nt; i++) {
    int id, l; if (fscanf(f, "%d %d", &id, &l) != 2) return 1; fgetc(f);
    K[i].id = id; K[i].len = l;
    if (id < 0) { K[i].t = malloc(l); if (fread(K[i].t, 1, l, f) != (size_t)l) return 1; }
    else I[id].cnt++;
  }
  fclose(f);
  char **N = malloc(ni * sizeof *N);
  for (int i = 0; i < ni; i++) N[i] = strdup(I[i].n);
  size_t t0n; char *t0 = build(N, &t0n); /* pre empty so this is just tokens */
  /* find shader text inside the elf */
  size_t at = en;
  for (size_t i = 0; i + t0n <= en; i++) if (!memcmp(e + i, t0, t0n)) { at = i; break; }
  if (at >= 8 && at != en) { pre = malloc(8); memcpy(pre, e + at - 8, 8); pre_n = 8; }
  else { pre = malloc(8); memset(pre, '0', 8); pre_n = 8; }
  free(t0);
  int nth = atoi(v[3]); for (int i = 0; i < nth; i++) T_[i] = malloc(2u << 24);
  size_t n; char *s0 = build(N, &n); double best = fast2(&P, T_[0], (const uint8_t *)s0, 8, n); free(s0);
  printf("start %.2f, %d symbols\n", best, ni); fflush(stdout); double st = best;
  srand(atoi(v[2]));
  W = malloc(ni * 8 * sizeof(int)); Wn = 0;
  for (int i = 0; i < ni; i++) if (!I[i].fix) for (int k = 0; k < 1 + (int)sqrt((double)I[i].cnt); k++) W[Wn++] = i;
  double lim = atof(v[1]); clock_t Tstart = clock(); long tries = 0, acc = 0; double lastp = 0;
  while (1) {
    double el = (double)(clock() - Tstart) / CLOCKS_PER_SEC; /* CPU time; wall is similar enough for a search */
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    static double wall0; if (!wall0) wall0 = ts.tv_sec + ts.tv_nsec * 1e-9;
    el = ts.tv_sec + ts.tv_nsec * 1e-9 - wall0;
    if (el > lim) break;
    if (el - lastp > 300) { lastp = el; printf("%.0fs %ld tries %ld acc %.2f\n", el, tries, acc, best); fflush(stdout); }
    char **nn[8]; double r[8]; pthread_t th[8]; struct EvJob jobs[8];
    for (int t = 0; t < nth; t++) {
      nn[t] = malloc(ni * sizeof(char *));
      while (!propose(N, nn[t])) { for (int i = 0; i < ni; i++) nn[t][i] = N[i]; }
      jobs[t].n = nn[t]; jobs[t].t = t;
      pthread_create(&th[t], 0, ev_th, &jobs[t]);
    }
    for (int t = 0; t < nth; t++) pthread_join(th[t], 0);
    for (int t = 0; t < nth; t++) r[t] = jobs[t].r;
    int b = 0; for (int t = 1; t < nth; t++) if (r[t] < r[b]) b = t;
    tries += nth;
    if (r[b] < best - .005 || (r[b] < best + .02 && rand() % 8 == 0)) {
      if (r[b] < best) acc++;
      best = r[b];
      for (int i = 0; i < ni; i++) N[i] = nn[b][i];
    }
  }
  printf("end %.2f (%.2f) after %ld tries\n", best, best - st, tries);
  f = fopen("ren.out", "w"); for (int i = 0; i < ni; i++) fprintf(f, "%s\n", N[i]); fclose(f);
  (void)c; return 0;
}
