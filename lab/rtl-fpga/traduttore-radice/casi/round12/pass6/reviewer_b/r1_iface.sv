interface cfg(input logic clk); logic [7:0] k; initial k = 7; function automatic logic [7:0] get(input logic [7:0] x); /* verilator no_inline_task */ return k ^ x; endfunction endinterface
module r1_iface(input clk, input [7:0] b, output logic [7:0] y); cfg c(clk); wire [7:0] m = c.get(8'd1); always_ff @(posedge clk) y <= b & m; endmodule
