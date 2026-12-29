module t(input clk, input [15:0] x, output logic h); wire [18:0] p = (x << 2) + x; always_ff @(posedge clk) h <= p == 19'd1235; endmodule
