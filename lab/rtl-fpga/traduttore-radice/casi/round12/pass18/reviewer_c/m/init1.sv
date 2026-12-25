module t(input clk, input [3:0] a, output reg [3:0] y, output [3:0] z); reg [3:0] c = 4'd7; initial y = 4'hA; always @(posedge clk) begin c <= c - 1; if (c == 0) y <= a; end assign z = c; endmodule
