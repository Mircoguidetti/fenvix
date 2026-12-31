module t(input clk, input [7:0] a, output logic [7:0] y);
 wire signed [3:0] s = a[3:0]; assign y = s * -4'sd3 + (s < 0 ? -s : s);
endmodule
