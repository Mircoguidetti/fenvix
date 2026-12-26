module t1_1024(input clk, input [1032:0] a, output logic [1023:0] y, output logic [1023:0] z);
 genvar i; generate for (i = 0; i < 1024; i = i + 1) begin : G
  always_ff @(posedge clk) begin y[i] <= a[i] ^ a[i+1]; z[i] <= a[i+2] & a[i+7]; end
 end endgenerate
endmodule
