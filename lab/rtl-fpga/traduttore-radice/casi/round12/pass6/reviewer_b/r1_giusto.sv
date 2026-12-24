interface cfg(input logic clk); logic [7:0] k; initial k = 7; function automatic logic [7:0] get(input logic [7:0] x); /* verilator no_inline_task */ return k ^ x; endfunction endinterface
module r1_giusto(input clk, input [7:0] b, output logic [7:0] y, z); cfg c(clk); always_ff @(posedge clk) y <= c.get(b); assign z = c.get(b); endmodule
