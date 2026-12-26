module t2_2048(input clk, input [2056:0] a, output logic [2047:0] y);
 genvar i; generate for (i = 0; i < 2048; i = i + 1) begin : G
  assign y[i] = a[i] ^ a[i+1] ^ a[i+3];
 end endgenerate
endmodule
