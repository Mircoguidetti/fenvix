"""sc.py NAME...: my families of circuits; seconds of verilator, translation, notes at 3 sizes"""
import sys,os,time,tempfile,shutil,signal
sys.path.insert(0,os.environ["FRONT"]); sys.setrecursionlimit(20000)
import check,netlist,tree
J="\n".join
def fsm(n): return f"module t(input clk, input [7:0] a, output reg [15:0] o, output reg [15:0] s); reg [15:0] x; always @* begin x = s; o = 0; case (s)\n"+J(f"16'd{i}: begin if (a[{i%8}]) x = 16'd{(i*7+1)%n}; else x = 16'd{(i+1)%n}; o = 16'd{i*37%65536}; end" for i in range(n))+"\ndefault: x = 0; endcase end always @(posedge clk) s <= x; endmodule\n"
def regs(n): return "module t(input clk, input we, input [15:0] a, input [31:0] d, output reg [31:0] q);\n"+J(f"reg [31:0] r{i};" for i in range(n))+"\nalways @(posedge clk) if (we) case (a)\n"+J(f"{i}: r{i} <= d;" for i in range(n))+"\nendcase\nalways @(posedge clk) case (a)\n"+J(f"{i}: q <= r{i};" for i in range(n))+"\ndefault: q <= 0; endcase endmodule\n"
def ifelse(n): return "module t(input clk, input [255:0] r, output reg [15:0] g);\nalways @(posedge clk) if (0) g <= 0;\n"+J(f"else if (r[{i%256}] ^ r[{(i*3+1)%256}]) g <= {i};" for i in range(n))+"\nendmodule\n"
def tree_(n): return f"module nd #(parameter N=2)(input [N*8-1:0] a, output [7:0] y); generate if (N==1) begin assign y = a; end else begin wire [7:0] l, r; nd #(N/2) x(a[N*4-1:0], l); nd #(N/2) z(a[N*8-1:N*4], r); assign y = l + (r ^ 8'd{n%256}); end endgenerate endmodule module t(input clk, input [{n*8-1}:0] a, output reg [7:0] y); wire [7:0] w; nd #({n}) u(a, w); always @(posedge clk) y <= w; endmodule\n"
def syst(n): return f"module pe(input clk, input [7:0] a, w, output reg [7:0] ao, output reg [7:0] wo, output reg [19:0] s); always @(posedge clk) begin ao <= a; wo <= w; s <= s + a * w; end endmodule module t(input clk, input [{n*8-1}:0] a, w, input [7:0] i, j, output [19:0] y); wire [7:0] h [0:{n-1}][0:{n}], v [0:{n}][0:{n-1}]; wire [19:0] s [0:{n-1}][0:{n-1}]; genvar r, c; generate for (r = 0; r < {n}; r = r + 1) begin : R assign h[r][0] = a[r*8 +: 8]; assign v[0][r] = w[r*8 +: 8]; for (c = 0; c < {n}; c = c + 1) begin : C pe u(clk, h[r][c], v[r][c], h[r][c+1], v[r+1][c], s[r][c]); end end endgenerate assign y = s[i][j]; endmodule\n"
def sort(n): return f"module t(input clk, input [{n*8-1}:0] a, output reg [{n*8-1}:0] y); reg [7:0] m [0:{n-1}]; reg [7:0] t; integer i, j; always @* begin for (i = 0; i < {n}; i = i + 1) m[i] = a[8*i +: 8]; for (i = 0; i < {n}; i = i + 1) for (j = i & 1; j < {n-1}; j = j + 2) if (m[j] > m[j+1]) begin t = m[j]; m[j] = m[j+1]; m[j+1] = t; end end always @(posedge clk) for (i = 0; i < {n}; i = i + 1) y[8*i +: 8] <= m[i]; endmodule\n".replace("integer i, j;","integer i, j; integer k;").replace("always @(posedge clk) for (i = 0; i < %d; i = i + 1) y[8*i +: 8] <= m[i]"%n,"always @(posedge clk) for (k = 0; k < %d; k = k + 1) y[8*k +: 8] <= m[k]"%n)
def xbar(n): return f"module t(input clk, input [{n}*32-1:0] d, input [{n}*8-1:0] s, input [{n-1}:0] v, output reg [{n}*32-1:0] q, output reg [{n-1}:0] r); integer i, j; always @(posedge clk) begin r <= 0; for (i = 0; i < {n}; i = i + 1) for (j = {n-1}; j >= 0; j = j - 1) if (v[j] && s[8*j +: 8] == i) begin q[32*i +: 32] <= d[32*j +: 32]; r[i] <= 1; end end endmodule\n"
def crc(n): return f"module t(input clk, rst, input [{n-1}:0] d, output reg [31:0] c); function [31:0] f(input [31:0] x, input [{n-1}:0] b); integer i; reg k; begin f = x; for (i = 0; i < {n}; i = i + 1) begin k = f[31] ^ b[i]; f = {{f[30:0], 1'b0}} ^ (k ? 32'h04c11db7 : 0); end end endfunction always @(posedge clk) if (rst) c <= ~0; else c <= f(c, d); endmodule\n"
def assigns(n): return f"module t(input clk, input [31:0] a, output reg [31:0] y);\n"+J(f"wire [31:0] w{i} = {'a' if i==0 else f'w{i-1}'} {'+-^|&'[i%5]} {{w{max(0,i-7)}[15:0], 16'd{i}}};" if i else "wire [31:0] w0 = a;" for i in range(n))+f"\nalways @(posedge clk) y <= w{n-1}; endmodule\n"
def cam(n): return f"module t(input clk, we, input [15:0] k, input [15:0] a, output reg [15:0] ix, output reg hit); reg [15:0] m [0:{n-1}]; reg [{n-1}:0] v; reg [{n-1}:0] h; integer i; always @(posedge clk) if (we) begin m[a] <= k; v[a] <= 1; end always @* begin h = 0; for (i = 0; i < {n}; i = i + 1) h[i] = v[i] && m[i] == k; end integer j; always @(posedge clk) begin hit <= |h; ix <= 0; for (j = {n-1}; j >= 0; j = j - 1) if (h[j]) ix <= j; end endmodule\n"
def rob(n): return f"module t(input clk, rst, a, c, input [7:0] ix, input [31:0] d, output reg [31:0] q, output full); typedef struct packed {{logic v, done; logic [4:0] rd; logic [31:0] x;}} e_t; e_t r [{n}]; logic [$clog2({n})-1:0] h, t; assign full = r[t].v; always_ff @(posedge clk) if (rst) begin for (int i = 0; i < {n}; i++) r[i] <= '0; h <= 0; t <= 0; end else begin if (a && !full) begin r[t].v <= 1; r[t].done <= 0; r[t].rd <= d[4:0]; t <= t + 1; end if (c) begin r[ix[$clog2({n})-1:0]].done <= 1; r[ix[$clog2({n})-1:0]].x <= d; end if (r[h].v && r[h].done) begin q <= r[h].x; r[h].v <= 0; h <= h + 1; end end endmodule\n"
def always_big(n): return "module t(input clk, input [31:0] a, b, output reg [31:0] y);\n"+J(f"reg [31:0] v{i};" for i in range(n))+"\nalways @* begin\n"+J(f"v{i} = {f'v{i-1}' if i else 'a'} + 1; if (a[{i%32}]) v{i} = v{i//2} ^ b;" for i in range(n))+f"\ny = v{n-1}; end endmodule\n"
def barrel(n): return f"module t(input clk, input [{n-1}:0] a, input [15:0] s, output reg [{n-1}:0] y, z); always @(posedge clk) begin y <= (a << s) | (a >> ({n} - s)); z <= $signed(a) >>> s; end endmodule\n"
def ticks(n): return "module t(input clk, input [7:0] a, output [7:0] y);\nwire [%d:0] c; assign c[0] = clk; assign y = c[%d:%d];\n"%(n,n,n-7)+J(f"reg q{i} = 0; always @(posedge c[{i}]) q{i} <= ~q{i}; assign c[{i+1}] = q{i};" for i in range(n))+"\nendmodule\n"
def hist(n): return f"module t(input clk, input [7:0] a, output reg [15:0] y); reg [15:0] b [0:{n-1}]; integer i; reg [15:0] s; always @(posedge clk) begin for (i = 0; i < {n}; i = i + 1) if (a == i) b[i] <= b[i] + 1; end always @* begin s = 0; for (int k = 0; k < {n}; k++) s = s + b[k]; end always @(posedge clk) y <= s; endmodule\n"
F=dict(fsm=(250,fsm),regs=(200,regs),ifelse=(300,ifelse),tree=(64,tree_),syst=(8,syst),sort=(12,sort),xbar=(8,xbar),crc=(64,crc),assigns=(300,assigns),cam=(64,cam),rob=(16,rob),abig=(100,always_big),barrel=(256,barrel),ticks=(8,ticks),hist=(64,hist))
def one(k,n):
    d=tempfile.mkdtemp(); p=d+"/t.sv"; open(p,"w").write(F[k][1](n)); os.mkdir(d+"/v")
    try:
        s=time.time(); tree.verilator([p],"t",d+"/v"); v=time.time()-s; t=tree.load(d+"/v",([p],"t",())); t.doubts(); a=time.process_time(); _,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0],None,False,True); b=time.process_time(); net.remarks(); return f"{v:.0f}/{b-a:.1f}/{time.process_time()-b:.1f}"
    except tree.Stop as e: return "STOP "+str(e)[:120]
    except Exception as e: return "BROKEN "+repr(e)[:200]
    finally: shutil.rmtree(d,ignore_errors=True)
if __name__=="__main__":
    L=int(os.environ.get("L","40"))
    def al(*_): raise TimeoutError
    signal.signal(signal.SIGALRM,al)
    for k in sys.argv[1:] or F:
        out=[]
        for m in (1,2,4):
            signal.alarm(L); r=one(k,F[k][0]*m); signal.alarm(0); out.append(f"{F[k][0]*m}: {r}")
            if "Timeout" in r: break
        print(k,"|"," ; ".join(out),flush=True)
