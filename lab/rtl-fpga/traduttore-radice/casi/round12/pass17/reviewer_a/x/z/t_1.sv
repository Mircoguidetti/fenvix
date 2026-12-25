module t_1(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; logic en = 1; always @* begin v = 3; if (en) v = 4; end assign y = v; endmodule
