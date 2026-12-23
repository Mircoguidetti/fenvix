module t(input clk, input a, input [1:0] x, output [3:0] y, output reg [3:0] k); always @(posedge clk) k <= x; reg [3:0] n = 4'd9; 
 task vuoto; begin end endtask
 always @(posedge clk) if (a) begin n[1:0] <= x; vuoto; end
 assign y = n; endmodule
