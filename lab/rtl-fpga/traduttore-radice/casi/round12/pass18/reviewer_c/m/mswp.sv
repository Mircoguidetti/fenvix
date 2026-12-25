module t(input clk, input [3:0] a, input l, output reg [3:0] x, y); always @(posedge clk) if (l) begin x <= a; y <= ~a; end else begin x <= y; y <= x; end endmodule
