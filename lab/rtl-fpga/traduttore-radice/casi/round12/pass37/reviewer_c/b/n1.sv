module n1 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<4;l++) y[$clog2(D)-1-l] = a[l]; endmodule
module n2 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y); localparam int L=$clog2(D); always_comb for (int l=0;l<L;l++) y[L-1-l] = a[l]; endmodule
module n3 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<$clog2(D);l++) y[$clog2(D)-1-l] = a[l]; endmodule
module n4 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=0;l<$clog2(D);l++) y[l] = a[l]; endmodule
module n5 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y); always_comb for (int l=$clog2(D)-1;l>=0;l--) y[l] = a[l]; endmodule
module n6 #(parameter int D=16) (input logic [15:0] a, output logic [3:0][3:0] y); always_comb for (int l=0;l<$clog2(D);l++) y[l/2*2+l%2] = a[l*4+:4]; endmodule
module n7 #(parameter int D=16) (input logic [31:0] a, output logic [31:0] y); always_comb for (int l=0;l<$bits(a)/8;l++) y[$bits(a)-8-8*l +: 8] = a[l*8+:8]; endmodule
module n8 #(parameter int D=16) (input logic clk, input logic [31:0] a, output logic [31:0] y); always_ff @(posedge clk) for (int l=0;l<$bits(a)/8;l++) y[($bits(y)/8-1-l)*8 +: 8] <= a[l*8+:8]; endmodule
module n9 #(parameter int D=16) (input logic clk, input logic [31:0] a, output logic [31:0] y); always_ff @(posedge clk) for (int l=0;l<$size(a);l++) y[$high(y)-l] <= a[l]; endmodule
module n10 #(parameter int D=16) (input logic clk, input logic [7:0][3:0] a, output logic [3:0] y [8]); always_ff @(posedge clk) for (int l=0;l<$size(a);l++) y[$size(y)-1-l] <= a[l]; endmodule
module n11 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y); function automatic int rev(int i); return $clog2(D)-1-i; endfunction always_comb for (int l=0;l<4;l++) y[rev(l)] = a[l]; endmodule
module n12 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y); for (genvar l=0;l<$clog2(D);l++) assign y[$clog2(D)-1-l] = a[l]; endmodule
module n13 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y); for (genvar l=0;l<$clog2(D);l++) always_comb y[$clog2(D)-1-l] = a[l]; endmodule
module n14 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y); always_comb begin y='0; for (int l=0;l<$clog2(D);l++) if (a[l]) y[$clog2(D)-1-l] = 1'b1; end endmodule
module n15 #(parameter int D=16) (input logic [3:0] a, output logic [D/4-1:0] y); always_comb begin y='0; for (int l=0;l<2**$clog2(D/4);l++) if (a[l]) y[2**$clog2(D/4)-1-l] = 1'b1; end endmodule
