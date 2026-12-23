module t(input clk, input [3:0] d, input en, output reg [3:0] q); reg [3:0] w; always @* begin w = 4'bz; if (en) w = d; end always @(posedge clk) q <= w; endmodule
