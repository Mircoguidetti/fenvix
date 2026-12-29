module t(input logic clk, input logic [9:0] a[0:4095], input logic [0:1023] v, output logic [4095:0] q); for (genvar g=0;g<4096;g++) always_ff @(posedge clk) q[g] <= v[a[g]]; endmodule
