module row2b(input clk, input en, input f, input [1:0] j, input [3:0] d, output [23:0] o);
logic [1:0][2:0][3:0] t;
always_latch if (en) if (j < 3) t[0][j] = d;
always_latch if (f) if (j < 3) t[1][j] = ~d;
assign o = t;
endmodule
