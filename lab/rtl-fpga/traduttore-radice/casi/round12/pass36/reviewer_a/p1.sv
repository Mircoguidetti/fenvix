module p1(input logic clk, input logic [15:0] a, output logic [15:0] q); function automatic int o(int k); return 4*k; endfunction
 for (genvar i=0;i<4;i++) always_ff @(posedge clk) q[o(i)+:4] <= a[o(i)+:4]+1; endmodule
