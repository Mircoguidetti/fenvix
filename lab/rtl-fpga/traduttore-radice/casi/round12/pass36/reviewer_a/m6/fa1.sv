module fa1(input logic clk, input logic [0:15] v, input logic [2:0] a, output logic [3:0] q); for (genvar g=0;g<4;g++) always_ff @(posedge clk) q[g]<=v[a+g*4]; endmodule
