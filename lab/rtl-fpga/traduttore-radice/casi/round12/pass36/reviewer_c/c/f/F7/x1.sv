package p; function logic [7:0] f(input logic [7:0] a); logic [7:0] t; t = a ^ 8'h5a; f = {t[3:0], t[7:4]}; endfunction function void sc(input logic [7:0] a, output logic [3:0] l, h); l = a[3:0]; h = a[7:4]; endfunction endpackage
module u import p::*; (input logic clk, input logic [7:0] a, output logic [7:0] y); logic [3:0] l, h; always_comb sc(f(a), l, h); always_ff @(posedge clk) y <= {l, h} + f(y); endmodule
module t(input logic clk, input logic [3:0][7:0] a, output logic [3:0][7:0] y); u i [3:0] (.clk, .a, .y); endmodule
