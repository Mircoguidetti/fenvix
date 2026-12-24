module t3(input clk, input [7:0] d, input [2:0] n, output logic [4:0] q);
  wire [4:0] w; genvar g; generate for (g = 0; g < 5; g++) begin : l assign w[g] = q[g] ^ d[1]; end endgenerate
  always_ff @(posedge clk)
    for (int i = 0; i < 5 && i <= n; i++) q[i] <= i == 0 ? d[0] : w[i-1];
endmodule
