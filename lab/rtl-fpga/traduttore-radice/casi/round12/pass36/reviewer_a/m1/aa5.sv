module aa5(input logic clk, input logic [7:0] a[2][3], output logic [7:0] q[3], input logic s); always_ff @(posedge clk) q <= a[s]; endmodule
