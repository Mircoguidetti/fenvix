"""each family is a function N -> source; time of translation. scale.py [name] sizes come with it"""
import subprocess,sys,os,time
D="/tmp/rev_g36_c/c/f/sc"; os.makedirs(D,exist_ok=True)
F={}
def fam(*sizes):
    def d(f): F[f.__name__]=(f,sizes); return f
    return d
@fam(32,128,512)
def cam(n): return f"module t #(parameter N={n})(input logic clk, we, input logic [$clog2(N)-1:0] wa, input logic [31:0] wd, k, output logic hit, output logic [$clog2(N)-1:0] id); logic [31:0] tag [N]; logic [N-1:0] v, m; always_ff @(posedge clk) if (we) begin tag[wa] <= wd; v[wa] <= 1; end always_comb begin for (int i=0;i<N;i++) m[i] = v[i] && tag[i] == k; hit = |m; id = 0; for (int i=N-1;i>=0;i--) if (m[i]) id = i; end endmodule"
@fam(8,32,64)
def lru(n): return f"module t #(parameter N={n})(input logic clk, rst, v, input logic [$clog2(N)-1:0] a, output logic [N-1:0] o); logic [N-1:0][N-1:0] m; always_ff @(posedge clk) if (rst) m <= '0; else if (v) begin m[a] <= '1; for (int i=0;i<N;i++) m[i][a] <= 1'b0; end always_comb for (int i=0;i<N;i++) o[i] = m[i] == 0; endmodule"
@fam(64,256,1024)
def crc(n): return f"module t #(parameter W={n})(input logic clk, input logic [W-1:0] d, input logic [W/8-1:0] k, output logic [31:0] c); function automatic logic [31:0] nx(logic [31:0] c, logic [7:0] b); nx = c ^ b; for (int i=0;i<8;i++) nx = nx[0] ? (nx >> 1) ^ 32'hEDB88320 : nx >> 1; endfunction logic [31:0] n; always_comb begin n = c; for (int i=0;i<W/8;i++) if (k[i]) n = nx(n, d[8*i+:8]); end always_ff @(posedge clk) c <= n; endmodule"
@fam(256,1024,4096)
def prio(n): return f"module t #(parameter N={n})(input logic [N-1:0] r, output logic [N-1:0] g, output logic [$clog2(N)-1:0] i, output logic v); always_comb begin g = '0; i = '0; v = 0; for (int k=0;k<N;k++) if (!v && r[k]) begin g[k] = 1; i = k; v = 1; end end endmodule"
@fam(64,512,4096)
def shft(n): return f"module t #(parameter N={n})(input logic clk, input logic [N-1:0] d, input logic [$clog2(N)-1:0] s, input logic [1:0] m, output logic [N-1:0] q); always_ff @(posedge clk) unique case (m) 0: q <= d << s; 1: q <= d >> s; 2: q <= $signed(d) >>> s; 3: q <= (d << s) | (d >> (N-s)); endcase endmodule"
@fam(16,64,256)
def structarr(n): return f"package p; typedef struct packed {{ logic v; logic [5:0] id; logic [31:0] d; logic [1:0] st; }} e_t; endpackage module t import p::*; #(parameter N={n})(input logic clk, rst_n, input logic a, input e_t e, input logic [N-1:0] done, input logic pop, output e_t o, output logic full); e_t [N-1:0] q, n; logic [$clog2(N)-1:0] h, l; always_comb begin n = q; full = &{{q[l].v}}; if (a && !q[l].v) n[l] = e; for (int i=0;i<N;i++) if (done[i] && q[i].v) n[i].st = 2; if (pop && q[h].st == 2) n[h] = '0; end assign o = q[h]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; h <= 0; l <= 0; end else begin q <= n; if (a && !q[l].v) l <= l + 1; if (pop && q[h].st == 2) h <= h + 1; end endmodule"
@fam(16,64,256)
def structunp(n): return structarr(n).replace("e_t [N-1:0] q, n;","e_t q [N], n [N];").replace("q <= '0;","for (int i=0;i<N;i++) q[i] <= '0;")
@fam(8,32,64)
def xpose(n): return f"module t #(parameter N={n})(input logic clk, input logic v, dir, input logic [N-1:0][7:0] i, output logic [N-1:0][7:0] o); logic [7:0] b [N][N]; always_ff @(posedge clk) if (v) for (int r=0;r<N;r++) for (int c=0;c<N;c++) if (dir) b[r][c] <= r == N-1 ? i[c] : b[r+1][c]; else b[r][c] <= c == N-1 ? i[r] : b[r][c+1]; always_comb for (int k=0;k<N;k++) o[k] = dir ? b[0][k] : b[k][0]; endmodule"
@fam(16,64,128)
def regfile_mp(n): return f"module t #(parameter N={n}, R=8, W=4)(input logic clk, input logic [W-1:0] we, input logic [W-1:0][$clog2(N)-1:0] wa, input logic [W-1:0][63:0] wd, input logic [R-1:0][$clog2(N)-1:0] ra, output logic [R-1:0][63:0] rd); logic [63:0] m [N]; for (genvar i=0;i<N;i++) always_ff @(posedge clk) for (int w=0;w<W;w++) if (we[w] && wa[w] == i) m[i] <= wd[w]; always_comb for (int r=0;r<R;r++) begin rd[r] = m[ra[r]]; for (int w=0;w<W;w++) if (we[w] && wa[w] == ra[r]) rd[r] = wd[w]; end endmodule"
@fam(16,64,256)
def bigcase(n): return f"module t(input logic clk, input logic [{n.bit_length()-1}:0] a, input logic we, input logic [31:0] d, output logic [31:0] q); " + " ".join(f"logic [31:0] r{i};" for i in range(n)) + " always_ff @(posedge clk) begin if (we) case (a) " + " ".join(f"{i}: r{i} <= d;" for i in range(n)) + " default:; endcase case (a) " + " ".join(f"{i}: q <= r{i} ^ r{(i+1)%n};" for i in range(n)) + " default: q <= '0; endcase end endmodule"
@fam(8,32,128)
def lanes_if(n): return f"interface b_if; logic [63:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface module st(input logic clk, rst_n, b_if.s i, b_if.m o); assign i.r = o.r | ~o.v; always_ff @(posedge clk or negedge rst_n) if (!rst_n) o.v <= 0; else if (i.r) o.v <= i.v; always_ff @(posedge clk) if (i.r && i.v) o.d <= i.d + 1; endmodule module t #(parameter N={n})(input logic clk, rst_n, input logic [63:0] d, input logic v, output logic r, output logic [63:0] q, output logic qv, input logic qr); b_if l [N+1](); assign l[0].d = d; assign l[0].v = v; assign r = l[0].r; for (genvar i=0;i<N;i++) st s(.clk, .rst_n, .i(l[i]), .o(l[i+1])); assign q = l[N].d; assign qv = l[N].v; assign l[N].r = qr; endmodule"
@fam(8,16,32)
def wallace(n): return f"module fa(input a,b,c, output s,o); assign s=a^b^c; assign o=a&b|c&(a^b); endmodule module t #(parameter N={n})(input logic [N-1:0] a,b, output logic [2*N-1:0] p); wire [N:0][N-1:0] s, c; assign s[0] = '0; assign c[0] = '0; wire [N-1:0][N-1:0] sn, cn; for (genvar i=0;i<N;i++) begin for (genvar j=0;j<N;j++) begin fa f(.a(a[j]&b[i]), .b(s[i][j]), .c(j==0?1'b0:cn[i][j-1]), .s(sn[i][j]), .o(cn[i][j])); end assign p[i] = sn[i][0]; assign s[i+1] = {{cn[i][N-1], sn[i][N-1:1]}}; assign c[i+1] = '0; end assign p[2*N-1:N] = s[N]; endmodule"
@fam(4,16,64)
def onehotmux2d(n): return f"module t #(parameter N={n}, W=128)(input logic clk, input logic [N-1:0][N-1:0] s, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q); logic [N-1:0][W-1:0] t; always_comb begin t = '0; for (int o=0;o<N;o++) for (int i=0;i<N;i++) if (s[o][i]) t[o] |= d[i]; end always_ff @(posedge clk) q <= t; endmodule"
@fam(16,64,256)
def score(n): return f"module t #(parameter N={n})(input logic clk, rst_n, input logic [3:0] iv, input logic [3:0][$clog2(N)-1:0] id, input logic [3:0] cv, input logic [3:0][$clog2(N)-1:0] cd, input logic [7:0][$clog2(N)-1:0] qd, output logic [7:0] b); logic [N-1:0] busy, set, clr; logic [N-1:0][2:0] cnt; always_comb begin set='0; clr='0; for (int i=0;i<4;i++) begin if (iv[i]) set[id[i]] = 1; if (cv[i]) clr[cd[i]] = 1; end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin busy <= '0; cnt <= '0; end else begin busy <= (busy | set) & ~clr; for (int i=0;i<N;i++) if (set[i] && !clr[i] && cnt[i] != 7) cnt[i] <= cnt[i] + 1; else if (clr[i] && !set[i] && cnt[i] != 0) cnt[i] <= cnt[i] - 1; end always_comb for (int i=0;i<8;i++) b[i] = busy[qd[i]] | cnt[qd[i]] == 7; endmodule"
@fam(16,32,64)
def rowrw(n): return f"module t #(parameter N={n})(input logic clk, we, input logic [$clog2(N)-1:0] wa, ra, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] q); logic [7:0] b [N][N]; always_ff @(posedge clk) begin if (we) for (int j=0;j<N;j++) b[wa][j] <= d[j]; for (int j=0;j<N;j++) q[j] <= b[ra][j]; end endmodule"
@fam(16,32,64)
def colw(n): return f"module t #(parameter N={n})(input logic clk, we, input logic [$clog2(N)-1:0] wa, input logic [N-1:0][7:0] d, input logic [N-1:0][7:0] a, output logic [N-1:0][23:0] q); logic [7:0] b [N][N]; always_ff @(posedge clk) begin if (we) for (int j=0;j<N;j++) b[j][wa] <= d[j]; end always_comb for (int i=0;i<N;i++) begin q[i] = '0; for (int j=0;j<N;j++) q[i] += b[i][j] * a[j]; end endmodule"
@fam(16,32,64)
def rowpk(n): return f"module t #(parameter N={n})(input logic clk, we, input logic [$clog2(N)-1:0] wa, ra, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] q, output logic [23:0] s); logic [N-1:0][N-1:0][7:0] b; always_ff @(posedge clk) begin if (we) for (int j=0;j<N;j++) b[wa][j] <= d[j]; for (int j=0;j<N;j++) q[j] <= b[ra][j]; end always_comb begin s = '0; for (int i=0;i<N;i++) s += b[i][i]; end endmodule"
@fam(16,64,128)
def colpk(n): return f"module t #(parameter N={n})(input logic clk, we, input logic [$clog2(N)-1:0] wa, ra, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] q); logic [N-1:0][N-1:0][7:0] b; always_ff @(posedge clk) begin if (we) for (int j=0;j<N;j++) b[j][wa] <= d[j]; for (int j=0;j<N;j++) q[j] <= b[j][ra]; end endmodule"
@fam(16,32,64)
def rowgen(n): return f"module t #(parameter N={n})(input logic clk, we, input logic [$clog2(N)-1:0] wa, ra, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] q); logic [7:0] b [N][N]; for (genvar j=0;j<N;j++) begin always_ff @(posedge clk) if (we) b[wa][j] <= d[j]; assign q[j] = b[ra][j]; end endmodule"
@fam(8,16,32)
def pingpong(n): return f"module t #(parameter N={n})(input logic clk, rst_n, sw, we, input logic [$clog2(N)-1:0] wa, ra, input logic signed [7:0] d [N], output logic signed [7:0] q [N]); logic signed [7:0] b [2][N][N]; logic s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else if (sw) s <= ~s; always_ff @(posedge clk) begin if (we) for (int j=0;j<N;j++) b[s][wa][j] <= d[j]; for (int j=0;j<N;j++) q[j] <= b[~s][j][ra]; end endmodule"
@fam(8,16,32)
def nextst(n): return f"module t #(parameter N={n})(input logic clk, rst_n, we, input logic [$clog2(N)-1:0] wa, input logic [N-1:0][7:0] d, input logic [N-1:0][7:0] a, output logic [N-1:0][23:0] q); logic [7:0] b [N][N], bn [N][N]; always_comb begin bn = b; if (we) for (int j=0;j<N;j++) bn[wa][j] = d[j]; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) b <= '{{default:'0}}; else b <= bn; always_comb for (int i=0;i<N;i++) begin q[i] = '0; for (int j=0;j<N;j++) q[i] += b[i][j] * a[j]; end endmodule"
for n,(f,sz) in F.items():
    if len(sys.argv)>1 and n not in sys.argv[1:]: continue
    for s in sz:
        p=f"{D}/{n}_{s}.sv"; open(p,"w").write(f(s)); a=time.time()
        try: o=subprocess.run([sys.executable,"-I","/tmp/rev_g36_c/tools/tr.py",p,"t"],capture_output=True,text=True,timeout=90,env=os.environ); o=(o.stdout+o.stderr[-200:]).strip()
        except subprocess.TimeoutExpired: o="TIMEOUT 90"
        print(f"{n:12}{s:6} T={time.time()-a:5.1f} {o[:330]}",flush=True)
        if time.time()-a>40: break
