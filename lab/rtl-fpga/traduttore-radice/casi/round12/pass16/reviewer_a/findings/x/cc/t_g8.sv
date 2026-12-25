module t_g8(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always @(posedge clk) begin : bl int c = 0; c = c + 1; w <= c; end always @(posedge clk) o <= w; endmodule
