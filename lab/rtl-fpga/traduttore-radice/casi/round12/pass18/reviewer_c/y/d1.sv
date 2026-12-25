module t(input clk, input [7:0] a, output logic [31:0] o); wire [31:0] off = {8'd0, 8'd5, 8'd3, 8'd0}; always_comb for (int i=0;i<4;i++) o[8*i +: 8] = 8'd100 / off[8*i +: 8] + 8'd3; endmodule
