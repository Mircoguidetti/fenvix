// j6 counter against a limit made of parts
module t(input clk, input [15:0] div, output reg tick); reg [17:0] c; always_ff @(posedge clk) if (c == {div, 2'b11}) begin c <= 0; tick <= 1; end else begin c <= c + 1; tick <= 0; end endmodule
