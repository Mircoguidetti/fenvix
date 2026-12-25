module t(input clk, input [7:0] a, b, input [2:0] c, output logic [7:0] y, l);
logic [7:0] tmp;
always_comb begin if (c[0]) tmp = a; y = c[0] ? tmp : b; end
always_latch if (!clk) begin if (c[1]) tmp = b; l = c[1] ? tmp : a; end
endmodule
