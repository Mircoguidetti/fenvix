module bc3(input logic clk, rst, input logic [7:0] a, output logic [7:0] q); always_ff @(posedge clk iff !rst) q<=a; endmodule
