// a18 constant logic from a register that never moves
module t(input clk, input a, input [15:0] c, output reg [15:0] y); reg r = 0; always @(posedge clk) r <= r & a; always @(r) y = c; endmodule
