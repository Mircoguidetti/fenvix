module p3 #(parameter int W[3]='{4,8,4})(input logic clk, input logic [15:0] a, output logic [15:0] q); function automatic int o(int k); int s=0; for (int i=0;i<k;i++) s+=W[i]; return s; endfunction
 for (genvar i=0;i<3;i++) begin:g localparam int O=o(i); always_ff @(posedge clk) q[O+:W[i]] <= a[O+:W[i]]+1; end endmodule
