//@@
module b1(input clk, input [1:0] en, we, input [1:0][3:0] be, input [1:0][4:0] a, input [1:0][31:0] d, output logic [1:0][31:0] q); logic [31:0] m [32]; for (genvar p=0;p<2;p++) always_ff @(posedge clk) if (en[p]) begin if (we[p]) for (int b=0;b<4;b++) if (be[p][b]) m[a[p]][b*8+:8] <= d[p][b*8+:8]; q[p] <= m[a[p]]; end endmodule
//@@
module b2(input [1:0] clk, input [1:0] en, we, input [1:0][3:0] be, input [1:0][2:0] a, input [1:0][31:0] d, output logic [1:0][31:0] q); logic [31:0] m [8]; for (genvar p=0;p<2;p++) always_ff @(posedge clk[p]) if (en[p]) begin if (we[p]) for (int b=0;b<4;b++) if (be[p][b]) m[a[p]][b*8+:8] <= d[p][b*8+:8]; q[p] <= m[a[p]]; end endmodule
//@@
module b3(input clk, rst, input [1:0] we, input [1:0][3:0] be, input [1:0][2:0] a, input [1:0][31:0] d, output logic [31:0] q); logic [31:0] m [8]; for (genvar p=0;p<2;p++) always_ff @(posedge clk) if (rst) for (int i=0;i<8;i++) m[i] <= 0; else if (we[p]) for (int b=0;b<4;b++) if (be[p][b]) m[a[p]][b*8+:8] <= d[p][b*8+:8]; assign q=m[a[0]]; endmodule
//@@
module b4(input clk, input [1:0] we, input [1:0][3:0] be, input [1:0][2:0] a, input [1:0][31:0] d, output logic [31:0] q); logic [3:0][7:0] m [8]; for (genvar p=0;p<2;p++) for (genvar b=0;b<4;b++) always_ff @(posedge clk) if (we[p] && be[p][b]) m[a[p]][b] <= d[p][b*8+:8]; assign q=m[a[0]]; endmodule
//@@
interface mi; logic we; logic [3:0] be; logic [2:0] a; logic [31:0] d; endinterface
module b5s(input clk, mi p [2], output [31:0] q); logic [31:0] m [8]; for (genvar i=0;i<2;i++) always_ff @(posedge clk) if (p[i].we) for (int b=0;b<4;b++) if (p[i].be[b]) m[p[i].a][b*8+:8] <= p[i].d[b*8+:8]; assign q=m[p[0].a]; endmodule
module b5(input clk, input [1:0] we, input [1:0][3:0] be, input [1:0][2:0] a, input [1:0][31:0] d, output logic [31:0] q); mi p [2] (); for (genvar i=0;i<2;i++) begin assign p[i].we=we[i]; assign p[i].be=be[i]; assign p[i].a=a[i]; assign p[i].d=d[i]; end b5s u(.*); endmodule
//@@
module b6(input clk, input [1:0] we, input [1:0][3:0] be, input [1:0][2:0] a, input [1:0][31:0] d, output logic [31:0] q); logic [31:0] m [8]; typedef struct packed {logic we; logic [3:0] be; logic [2:0] a; logic [31:0] d;} r_t; r_t [1:0] r; for (genvar p=0;p<2;p++) begin always_ff @(posedge clk) r[p] <= '{we:we[p], be:be[p], a:a[p], d:d[p]}; always_ff @(posedge clk) if (r[p].we) for (int b=0;b<4;b++) if (r[p].be[b]) m[r[p].a][b*8+:8] <= r[p].d[b*8+:8]; end assign q=m[a[0]]; endmodule
//@@
module b7(input clk, input [1:0] we, input [1:0][2:0] a, input [1:0][31:0] d, output logic [31:0] q); logic [31:0] m [8]; logic [2:0] aa [2]; logic [31:0] dd [2]; always_comb for (int i=0;i<2;i++) begin aa[i]=a[i]; dd[i]=d[1-i]; end for (genvar p=0;p<2;p++) always_ff @(posedge clk) if (we[p]) for (int b=0;b<4;b++) if (aa[p][0] || b!=p) m[aa[p]][b*8+:8] <= dd[p][b*8+:8]; assign q=m[a[0]]; endmodule
//@@
module b8(input clk, rst, input [3:0] v, input [3:0][1:0] t, input [3:0][7:0] d, output logic [3:0][7:0] acc, output logic [3:0] hit); for (genvar p=0;p<4;p++) always_ff @(posedge clk or posedge rst) if (rst) begin acc <= '0; hit <= '0; end else if (v[p]) begin acc[t[p]] <= acc[t[p]] + d[p]; hit[t[p]] <= 1; end endmodule
