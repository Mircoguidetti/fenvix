//--- p1
module pc #(parameter N = 16)(input [N-1:0] x, output [$clog2(N):0] y); generate if (N == 1) assign y = x; else begin wire [$clog2(N/2):0] a, b; pc #(N/2) l(x[N/2-1:0], a); pc #(N-N/2) h(x[N-1:N/2], b); assign y = a + b; end endgenerate endmodule
module t(input [15:0] x, output [4:0] y); pc u(x, y); endmodule
//--- p2
module pe(input clk, input signed [7:0] a, w, input signed [19:0] s, output logic signed [7:0] ao, output logic signed [19:0] so); always_ff @(posedge clk) begin ao <= a; so <= s + a * w; end endmodule
module t(input clk, input signed [7:0] a [3], w, output signed [19:0] s [3]); wire signed [7:0] x [3][4]; wire signed [19:0] p [4][3]; for (genvar i = 0; i < 3; i++) begin : r assign x[i][0] = a[i]; assign p[0][i] = 0; assign s[i] = p[3][i]; for (genvar j = 0; j < 3; j++) begin : c pe u(clk, x[i][j], w + 8'(i*j), p[i][j], x[i][j+1], p[i+1][j]); end end endmodule
//--- p3
module t(input clk, rst_n, input [3:0] req, output logic [3:0] gnt); logic [1:0] ptr; always_comb begin gnt = '0; for (int k = 0; k < 4; k++) begin automatic logic [1:0] ix = ptr + 2'(k); if (req[ix] && gnt == 0) gnt[ix] = 1'b1; end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) ptr <= 0; else for (int k = 0; k < 4; k++) if (gnt[k]) ptr <= 2'(k + 1); endmodule
//--- p4
module t(input wclk, rclk, rst_n, input w, r, input [7:0] d, output logic [7:0] q, output full, empty); logic [7:0] m [8]; logic [3:0] wb, wg, rb, rg, w1, w2, r1, r2; wire [3:0] wbn = wb + (w & ~full), rbn = rb + (r & ~empty); always_ff @(posedge wclk or negedge rst_n) if (!rst_n) begin {wb, wg, r2, r1} <= '0; end else begin wb <= wbn; wg <= wbn ^ (wbn >> 1); {r2, r1} <= {r1, rg}; end always_ff @(posedge rclk or negedge rst_n) if (!rst_n) {rb, rg, w2, w1} <= '0; else begin rb <= rbn; rg <= rbn ^ (rbn >> 1); {w2, w1} <= {w1, wg}; end always_ff @(posedge wclk) if (w & ~full) m[wb[2:0]] <= d; assign q = m[rb[2:0]]; assign full = wg == {~r2[3:2], r2[1:0]}; assign empty = rg == w2; endmodule
//--- p5
module t(input clk, rst, input [31:0] a, b, input st, output logic [31:0] q, r, output logic dn); logic [5:0] n; logic [63:0] ac; always_ff @(posedge clk) begin dn <= 0; if (rst) n <= 0; else if (n == 0) begin if (st) begin ac <= {32'b0, a}; n <= 32; end end else begin logic [32:0] s; s = ac[63:31] - {1'b0, b}; if (s[32]) ac <= {ac[62:0], 1'b0}; else ac <= {s[31:0], ac[30:0], 1'b1}; n <= n - 1; dn <= n == 1; end end assign {r, q} = ac; endmodule
//--- p6
module t(input clk, input [3:0] be, input [5:0] ad, input [31:0] wd, output logic [31:0] rd); logic [31:0] m [64]; always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) if (be[i]) m[ad][8*i +: 8] <= wd[8*i +: 8]; rd <= m[ad]; end endmodule
//--- p7
module t(input clk, input [1:0] way, input hit, output logic [1:0] vic); logic [2:0] p; always_ff @(posedge clk) if (hit) begin p[0] <= ~way[1]; if (way[1]) p[2] <= ~way[0]; else p[1] <= ~way[0]; end assign vic = p[0] ? {1'b1, p[2]} : {1'b0, p[1]}; endmodule
//--- p8
interface ax; logic v, r; logic [7:0] d; modport s(input v, d, output r); modport m(output v, d, input r); endinterface
module sk(input clk, rst, ax.s i, ax.m o); logic [7:0] b; logic f; assign i.r = ~f; always_ff @(posedge clk) if (rst) begin f <= 0; o.v <= 0; end else begin if (o.r | ~o.v) begin o.v <= f | i.v; o.d <= f ? b : i.d; f <= 0; end else if (i.v & i.r) begin f <= 1; b <= i.d; end end endmodule
module t(input clk, rst, input v, input [7:0] d, input r, output rr, vv, output [7:0] dd); ax l [3](); assign l[0].v = v; assign l[0].d = d; assign rr = l[0].r; assign vv = l[2].v; assign dd = l[2].d; assign l[2].r = r; for (genvar g = 0; g < 2; g++) begin : k sk s(clk, rst, l[g], l[g+1]); end endmodule
//--- p9
module t(input clk, input [7:0] d, input scl, inout sda, output logic [7:0] q); logic o; assign sda = o ? 1'b0 : 1'bz; always_ff @(posedge clk) begin o <= d[0]; q <= {q, sda}; end endmodule
//--- p10
module t(input clk, input [7:0] d, output logic [7:0] q); typedef struct {logic [7:0] a; logic b;} s_t; s_t r; always_ff @(posedge clk) begin r.a <= d; r.b <= ^d; end assign q = r.a ^ {8{r.b}}; endmodule
//--- p11
module t(input clk, input [7:0] d, output logic [7:0] q); typedef struct packed {logic v; logic [6:0] t;} e_t; e_t [3:0] a; e_t b [4]; always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin if (i == d[1:0]) begin a[i].v <= 1; a[i].t <= d[7:1]; b[i] <= '{v: d[2], t: a[i].t}; end end end assign q = a[d[4:3]] ^ b[d[6:5]]; endmodule
//--- p12
module t(input clk, input [2:0] s, input [7:0] d, output logic [7:0] q); logic [7:0] r [1:8]; always_ff @(posedge clk) begin r[1] <= d; for (int i = 2; i <= 8; i++) r[i] <= r[i-1]; end assign q = r[s + 1]; endmodule
//--- p13
module t(input clk, rst, input a, b, output logic [3:0] y); enum logic [3:0] {I = 4'b0001, W = 4'b0010, X = 4'b0100, Z = 4'b1000} s, n; always_ff @(posedge clk, posedge rst) if (rst) s <= I; else s <= n; always_comb begin n = s; unique case (1'b1) s[0]: if (a) n = W; s[1]: if (b) n = X; s[2]: n = Z; s[3]: if (!a) n = I; endcase end assign y = s; endmodule
//--- p14
module t(input clk, input [15:0] a, b, output logic [31:0] y); logic [31:0] pp [16], s [5][16]; always_comb begin for (int i = 0; i < 16; i++) pp[i] = a[i] ? 32'(b) << i : 0; s[0] = pp; for (int l = 0; l < 4; l++) begin for (int i = 0; i < 16; i++) s[l+1][i] = 0; for (int i = 0; i < (8 >> l); i++) s[l+1][i] = s[l][2*i] + s[l][2*i+1]; end end always_ff @(posedge clk) y <= s[4][0]; endmodule
//--- p15
module t(input clk, input [7:0] d, input we, input [3:0] ad, output [7:0] q); reg [7:0] m [0:15]; integer i; initial for (i = 0; i < 16; i = i + 1) m[i] = 8'h0; reg [3:0] ar; always @(posedge clk) begin if (we) m[ad] <= d; ar <= ad; end assign q = m[ar]; endmodule
