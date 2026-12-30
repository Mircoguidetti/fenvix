//@@
module x1(input clk, rst_n, input [3:0][15:0] a, b, input vld, input [4:0] sh, input rnd, output logic signed [15:0] y, output logic ov); // MAC, round, saturate
 logic signed [39:0] acc, s, r; always_comb begin s = acc; for (int i=0;i<4;i++) s += 40'($signed(a[i]) * $signed(b[i])); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc <= '0; else if (vld) acc <= s;
 always_comb begin r = rnd && sh != 0 ? acc + (40'sd1 <<< (sh-1)) : acc; r = r >>> sh; ov = r > 40'sd32767 || r < -40'sd32768; y = ov ? (r[39] ? 16'sh8000 : 16'sh7fff) : r[15:0]; end endmodule
//@@
module x2(input clk, input [31:0] a, b, output logic [31:0] y); // fp32 mul, flush denormals
 wire sa=a[31], sb=b[31]; wire [7:0] ea=a[30:23], eb=b[30:23]; wire [47:0] p = {ea!=0,a[22:0]} * {eb!=0,b[22:0]}; logic signed [9:0] e; logic [23:0] m; logic g, st;
 always_comb begin e = $signed({2'b0,ea}) + $signed({2'b0,eb}) - 10'sd127 + 10'(p[47]); {m,g} = p[47] ? {p[47:24], p[23]} : {p[46:23], p[22]}; st = p[47] ? |p[22:0] : |p[21:0]; if (g & (st | m[0])) begin {g, m} = {1'b0, m} + 25'd1; if (g) begin m = 24'h800000; e++; end end end
 always_ff @(posedge clk) if (&ea | &eb) y <= {sa^sb, 8'hff, 23'(|a[22:0] | |b[22:0])}; else if (e <= 0 || ea==0 || eb==0) y <= {sa^sb, 31'd0}; else if (e >= 255) y <= {sa^sb, 8'hff, 23'd0}; else y <= {sa^sb, e[7:0], m[22:0]}; endmodule
//@@
module x3 #(parameter int N=16)(input clk, rst, input [N-1:0][15:0] d, input [N-1:0] keep, output logic [N-1:0][15:0] q, output logic [$clog2(N+1)-1:0] n); // compactor
 logic [N-1:0][15:0] c; logic [$clog2(N+1)-1:0] k; always_comb begin c = '0; k = '0; for (int i=0;i<N;i++) if (keep[i]) begin c[k[$clog2(N)-1:0]] = d[i]; k++; end end always_ff @(posedge clk) if (rst) begin q<='0; n<='0; end else begin q<=c; n<=k; end endmodule
//@@
module x4(input clk, rst, input [7:0] req, input adv, output logic [7:0] gnt, output logic [2:0] id); // round robin
 logic [7:0] mask; wire [7:0] m = req & mask; wire [7:0] gm = m & (~m + 1), gu = req & -req; assign gnt = |m ? gm : gu;
 always_comb begin id='0; foreach (gnt[i]) if (gnt[i]) id |= 3'(i); end always_ff @(posedge clk) if (rst) mask <= '1; else if (adv && |req) mask <= ~((gnt - 1) | gnt); endmodule
//@@
module x5(input clk, rst, input [3:0] v, input [3:0][1:0] dst, input [3:0][15:0] d, input [3:0] rdy, output logic [3:0] ov, ack, output logic [3:0][15:0] o); // xbar with rr
 logic [3:0][1:0] ptr; logic [3:0][3:0] g; always_comb begin g='0; o='0; ov='0; ack='0; for (int t=0;t<4;t++) for (int k=0;k<4;k++) begin automatic logic [1:0] s = ptr[t] + 2'(k); if (!ov[t] && v[s] && dst[s]==t) begin ov[t]=1; g[t][s]=1; o[t]=d[s]; ack[s]=rdy[t]; end end end
 always_ff @(posedge clk) if (rst) ptr<='0; else for (int t=0;t<4;t++) if (ov[t] & rdy[t]) for (int s=0;s<4;s++) if (g[t][s]) ptr[t] <= 2'(s+1); endmodule
//@@
module x6(input clk, en, te, input [7:0] d, output logic [7:0] q, output [7:0] z); logic l; always_latch if (!clk) l <= en | te; wire g = clk & l; always_ff @(posedge g) q <= d; logic [7:0] r [4]; always_ff @(posedge g) begin r[0] <= q; for (int i=1;i<4;i++) r[i] <= r[i-1]; end assign z = r[3]; endmodule
//@@
module x7(input clk, input wen, input [3:0] ben, input [5:0] wa, ra, input [31:0] wd, output logic [31:0] rd, input bank, sw, output logic [31:0] rb); // two banks, byte enable, write first
 logic [31:0] m [2][64]; logic b; always_ff @(posedge clk) begin if (sw) b <= ~b; if (wen) for (int i=0;i<4;i++) if (ben[i]) m[b][wa][i*8+:8] <= wd[i*8+:8]; rd <= m[~b][ra]; for (int i=0;i<4;i++) rb[i*8+:8] <= wen && ben[i] && wa==ra ? wd[i*8+:8] : m[b][ra][i*8+:8]; end endmodule
//@@
module x8(input clk, rst, input [7:0] opa, input [2:0] op, input [7:0] opb, output logic [7:0] y, output logic z); typedef enum logic [2:0] {ADD, SUB, AND_, OR_, SLT, SLL, SRA, MIN} op_e; op_e o; assign o = op_e'(op); logic [7:0] r;
 always_comb unique case (o) ADD: r = opa+opb; SUB: r = opa-opb; AND_: r=opa&opb; OR_: r=opa|opb; SLT: r = 8'($signed(opa)<$signed(opb)); SLL: r = opa << opb[2:0]; SRA: r = $signed(opa) >>> opb[2:0]; MIN: r = $signed(opa)<$signed(opb)?opa:opb; endcase
 always_ff @(posedge clk) if (rst) y<=0; else y<=r; assign z = y==0; endmodule
//@@
module x9sub #(parameter type T=logic, parameter int D=2)(input clk, input T i, output T o); T p [D]; always_ff @(posedge clk) begin p[0] <= i; for (int k=1;k<D;k++) p[k] <= p[k-1]; end assign o = p[D-1]; endmodule
module x9(input clk, input [12:0] a, output [12:0] b, output [3:0] c); typedef struct packed {logic [3:0] t; union packed {logic [8:0] r; struct packed {logic s; logic [7:0] v;} f;} u;} t_t; t_t x, y; assign x = a; x9sub #(.T(t_t), .D(3)) u(.clk, .i(x), .o(y)); assign b = {y.t, y.u.f.s, y.u.r[7:0]}; x9sub #(.T(logic [3:0])) w(.clk, .i(y.t), .o(c)); endmodule
//@@
module x10(input wclk, rclk, rst, push, pop, input [7:0] d, output [7:0] q, output full, empty); logic [7:0] m [8]; logic [3:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic [3:0] g(input [3:0] b); return b ^ (b>>1); endfunction wire [3:0] wn = wb + (push&~full), rn = rb + (pop&~empty);
 always_ff @(posedge wclk or posedge rst) if (rst) begin wb<=0; wg<=0; r1<=0; r2<=0; end else begin wb<=wn; wg<=g(wn); {r2,r1}<={r1,rg}; end always_ff @(posedge wclk) if (push&~full) m[wb[2:0]]<=d;
 always_ff @(posedge rclk or posedge rst) if (rst) begin rb<=0; rg<=0; w1<=0; w2<=0; end else begin rb<=rn; rg<=g(rn); {w2,w1}<={w1,wg}; end assign q=m[rb[2:0]]; assign empty = rg==w2; assign full = wg=={~r2[3:2],r2[1:0]}; endmodule
//@@
module x11(input clk, input [127:0] a, input [6:0] s, input [3:0] sz, output logic [127:0] y, output logic [7:0] lz); always_comb begin lz = 8'd128; for (int i=0;i<128;i++) if (a[i]) lz = 8'(127-i); end always_ff @(posedge clk) y <= (a << lz[6:0]) | (a >> s) ^ ((128'd1 << sz) - 1); endmodule
//@@
module x12(input clk, rst, input start, input [15:0] n, dv, output logic [15:0] q, r, output logic done); logic [4:0] c; logic [15:0] a, b, d; logic [16:0] t; assign t = {a[14:0], b[15]} - {1'b0, d};
 always_ff @(posedge clk) if (rst) begin c<=0; done<=0; end else if (start) begin c<=16; a<=0; b<=n; d<=dv; done<=0; end else if (c!=0) begin if (!t[16]) begin a<=t[15:0]; b<={b[14:0],1'b1}; end else begin a<={a[14:0],b[15]}; b<={b[14:0],1'b0}; end c<=c-1; done<=c==1; end assign q=b; assign r=a; endmodule
