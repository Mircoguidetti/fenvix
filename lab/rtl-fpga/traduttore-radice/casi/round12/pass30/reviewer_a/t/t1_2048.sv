module t1_2048(input clk, input [2056:0] a, output logic [2047:0] y, output logic [2047:0] z);
 genvar i; generate for (i = 0; i < 2048; i = i + 1) begin : G
  always_ff @(posedge clk) begin y[i] <= a[i] ^ a[i+1]; z[i] <= a[i+2] & a[i+7]; end
 end endgenerate
endmodule
