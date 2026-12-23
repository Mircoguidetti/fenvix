module t(input clk, input rst_n, input [3:0] x, output [3:0] y, output reg [3:0] k); always @(posedge clk) k <= x; reg [3:0] n = 4'd3; 
 task vuoto; begin end endtask
 always @(posedge clk or negedge rst_n) if (!rst_n) n <= 4'd9; else begin n <= x; vuoto; end
 assign y = n; endmodule
