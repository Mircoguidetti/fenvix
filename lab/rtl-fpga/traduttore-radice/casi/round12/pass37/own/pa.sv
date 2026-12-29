package p; localparam int A[3] = '{4,2,7}; localparam int unsigned B[0:3] = '{default:8}; localparam int D[2:0]='{9,5,4}; endpackage
module pa0 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<4;l++) y[A[0]-1-l] = a[l]; endmodule
module pa1 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb begin y=0; for (int l=0;l<4;l++) y[A[2]-1-l] = a[l]; end endmodule
module pa2 import p::*; (input logic [7:0] a, output logic [7:0] y); always_comb for (int l=0;l<8;l++) y[B[2]-1-l] = a[l]; endmodule
module pa3 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<4;l++) y[D[0]-1-l] = a[l]; endmodule
module pa4 import p::*; (input logic [3:0] a, output logic [3:0] y); always_comb begin y=0; for (int l=0;l<4;l++) y[D[1]-1-l] = a[l]; end endmodule
module pa5 import p::*; (input logic [1:0] i, input logic [3:0] a, output logic [3:0] y); always_comb begin y=0; for (int l=0;l<4;l++) y[A[i]-1-l] = a[l]; end endmodule
