module t(input clk, input [7:0] a, output logic [31:0] o); wire [7:0] z = 0, h = 100, f = 5; always_comb for (int i=0;i<4;i++) o[8*i +: 8] = h / (i == 0 ? z : i == 1 ? f : a) + 8'd3; endmodule
