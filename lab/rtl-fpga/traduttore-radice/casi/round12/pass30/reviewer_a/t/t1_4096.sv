module t1_4096(input clk, input [4104:0] a, output logic [4095:0] y, output logic [4095:0] z);
 genvar i; generate for (i = 0; i < 4096; i = i + 1) begin : G
  always_ff @(posedge clk) begin y[i] <= a[i] ^ a[i+1]; z[i] <= a[i+2] & a[i+7]; end
 end endgenerate
endmodule
