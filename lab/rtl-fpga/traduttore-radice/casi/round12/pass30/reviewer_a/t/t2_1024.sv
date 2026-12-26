module t2_1024(input clk, input [1032:0] a, output logic [1023:0] y);
 genvar i; generate for (i = 0; i < 1024; i = i + 1) begin : G
  assign y[i] = a[i] ^ a[i+1] ^ a[i+3];
 end endgenerate
endmodule
