module t(input clk, input [3:0] x, output [3:0] y, output reg [3:0] k); always @(posedge clk) k <= x; reg [3:0] n = 4'd3; wire nclk = ~clk;
 task vuoto; begin end endtask
 always @(posedge nclk) begin n <= x + 4'd5; vuoto; end
 assign y = n; endmodule
