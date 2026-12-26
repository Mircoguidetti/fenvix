module t(input clk, input [2:0] p, output reg [8:1] q); always @(posedge clk) begin q <= 0; q[(p + 3'd1) % 3'd5] <= 1; end endmodule
