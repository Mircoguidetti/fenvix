module fa3(input logic clk, input logic [8:1] v, input logic [2:0] a, output logic [3:0] q); for (genvar g=0;g<4;g++) always_ff @(posedge clk) q[g]<=v[a+g]; endmodule
