module t_g5(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always @(*) begin w[3:0] = 1; w[7:4] = a[3:0]; end always @(posedge clk) o <= w; endmodule
