module fa5(input logic clk, input logic [7:0] d, input logic signed [3:0] a, output logic [0:15] q); for (genvar g=0;g<2;g++) always_ff @(posedge clk) q[a+g*8]<=d[g]; endmodule
