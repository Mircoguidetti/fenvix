module t2_512(input clk, input [520:0] a, output logic [511:0] y);
 genvar i; generate for (i = 0; i < 512; i = i + 1) begin : G
  assign y[i] = a[i] ^ a[i+1] ^ a[i+3];
 end endgenerate
endmodule
