module t(input clk, input [7:0] a, output logic signed [7:0] y);
 assign y = $signed(a) >>> 2 <<< 1;
endmodule
