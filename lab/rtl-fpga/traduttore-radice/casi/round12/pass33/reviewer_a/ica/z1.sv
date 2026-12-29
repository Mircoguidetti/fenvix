module t(input clk, input [0:0] s, input [127:0] i2, input signed [30:0] i4, input signed [129:0] w2, input [0:0] i3, output logic [0:0] r3);
 always_ff @(posedge clk) case (s) 0: r3 <= ((r3 ~^ w2) - w2); 1, 2: r3 <= ((~64'sh0) & (i2[19:0] + i4)); 3'h0: r3 <= (w2 % 10); default: r3 <= i3; endcase
endmodule
