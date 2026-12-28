// e24 part select wide off by one
module t(input clk, input [3:0] i, input [95:0] f, output logic [7:0] y); assign y = i < 13 ? f[i*8 +: 8] : 8'd0; endmodule
