interface cfg(input logic clk); logic [7:0] k; initial k = 7; function automatic logic [7:0] get(); /* verilator no_inline_task */ return k; endfunction endinterface
module c5(input clk, input [7:0] b, output logic [7:0] y); cfg c(clk); always_ff @(posedge clk) y <= b & c.get(); endmodule
