module p4(input logic clk, input logic [15:0] a, output logic [3:0] q); function automatic int o(int k); int s=0; for (int i=0;i<k;i++) s+=4; return s; endfunction
 for (genvar i=0;i<4;i++) begin always_ff @(posedge clk) q[i] <= a[o(i)]; end endmodule
