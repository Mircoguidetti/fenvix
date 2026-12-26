module row3(input clk, input en, input f, input [2:0] j, input [3:0] d, output [23:0] o);
logic [1:0][2:0][3:0] t;
always_ff @(posedge clk) if (j < 3) t[0][j] <= d;
always_ff @(posedge clk) if (j < 3) t[1][j] <= ~d;
assign o = t;
endmodule
module row3l(input clk, input en, input f, input [2:0] j, input [3:0] d, output [23:0] o);
logic [1:0][2:0][3:0] t;
always_latch if (en) if (j < 3) t[0][j] = d;
always_latch if (f) if (j < 3) t[1][j] = ~d;
assign o = t;
endmodule
module row3c(input clk, input en, input f, input [2:0] j, input [3:0] d, output [23:0] o);
logic [1:0][2:0][3:0] t;
always_latch if (en) if (j < 3 && f) t[0][j] = d;
always_latch if (f) if (j < 3 && en) t[1][j] = ~d;
assign o = t;
endmodule
