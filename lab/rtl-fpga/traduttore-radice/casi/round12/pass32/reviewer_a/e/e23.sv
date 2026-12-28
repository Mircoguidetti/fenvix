// e23 part select off by
module t(input clk, input [2:0] i, input [39:0] f, output logic [7:0] y); assign y = i < 6 ? f[i*8 +: 8] : 8'd0; endmodule
