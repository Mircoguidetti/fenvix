// top k1a
// top k1b
// top k1c
// top k1d
// top k1e
// top k1f
// top k1g
// top k1h
module k1a(input logic clk, input logic a,b, input logic [1:0] d,e, output logic [1:0][1:0][1:0] x); // two processes, may be the same bank
 always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][a] <= d; always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][b] <= e; endmodule
module k1b(input logic clk, input logic a, input logic [1:0] d,e, output logic [1:0][1:0][1:0] x); // never the same
 always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][a] <= d; always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][~a] <= e; endmodule
module k1c(input logic clk, input logic a, input logic [1:0] d,e, output logic [1:0][1:0][1:0] x); // process j writes its lane of the bank
 for (genvar j=0;j<2;j++) always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][a][j] <= d[j]^e[i]; endmodule
module k1d(input logic clk, input logic a,b, input logic [1:0] d,e, output logic [1:0][1:0][1:0] x); // comb and clocked in the same vector
 always_comb for (int i=0;i<2;i++) begin x[i][0]=d+2'(i); end always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][1] <= x[i][0]^e; endmodule
module k1e(input logic clk, input logic a,b, input logic [1:0] d,e, output logic [1:0][3:0][1:0] x); // banks 0..1 by one, 2..3 by the other
 always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][{1'b0,a}] <= d; always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][{1'b1,b}] <= x[i][{1'b0,a}]+e; endmodule
module k1f(input logic clk, input logic a,b, input logic [1:0] d,e, output logic [1:0][3:0][1:0] x); // the second one reads with =
 always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][{1'b0,a}] = d+2'(i); always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][{1'b1,b}] <= x[i][{1'b0,a}]+e; endmodule
module k1g(input logic clk, input logic a,b, input logic [1:0] d,e, output logic [1:0][3:0][1:0] x,y); // comb with a variable bank and the rest from another comb
 always_comb begin for (int i=0;i<2;i++) begin x[i][0]=d; x[i][1]=e; x[i][{1'b0,a}]=d^e; end end always_comb for (int i=0;i<2;i++) begin x[i][3:2]={2{x[i][{1'b0,b}]}}; x[i][{1'b1,a}]=2'(i); end always_ff @(posedge clk) y<=x; endmodule
module k1h(input logic clk, input logic a,b,w, input logic [1:0] d,e, output logic [1:0][3:0][1:0] x); // overlapping sets of places: {0,1} and {1,2}
 always_ff @(posedge clk) for (int i=0;i<2;i++) x[i][a?1:0] <= d; always_ff @(posedge clk) if (w) for (int i=0;i<2;i++) x[i][b?2:1] <= e; endmodule
