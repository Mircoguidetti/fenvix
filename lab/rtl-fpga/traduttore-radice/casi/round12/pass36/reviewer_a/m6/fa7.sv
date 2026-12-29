module sb #(parameter L=0)(input logic clk, input logic [31+L:L] v, input logic [4:0] a, output logic [3:0] q); always_ff @(posedge clk) q<=v[a +: 4]; endmodule
module fa7(input logic clk, input logic [31:0] v, input logic [4:0] a, output logic [3:0] q, r, s); sb #(0) x(clk,v,a,q); sb #(4) y(clk,v,a,r); sb #(-4) z(clk,v,a,s); endmodule
