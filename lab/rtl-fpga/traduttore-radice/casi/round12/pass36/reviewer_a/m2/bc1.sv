module bc1(input logic clk, input logic [7:0] a, output logic [7:0] q, output real r); always_ff @(posedge clk) q<=a; endmodule
