module t_g6(input clk, input [7:0] a, output reg [7:0] o, output reg [7:0] p); reg [7:0] w = 5; always @(*) begin w = 1; p = a; end always @(posedge clk) o <= w; endmodule
