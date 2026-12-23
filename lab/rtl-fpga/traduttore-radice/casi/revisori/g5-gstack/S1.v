module t(input clk, input rst_n, input [3:0] x, output [3:0] y, output reg [3:0] k); always @(posedge clk) k <= x; reg [3:0] n; wire r = ~rst_n;
 task vuoto; begin end endtask
 always @(posedge clk or posedge r) if (r) n <= 4'd9; else begin n <= x; vuoto; end
 assign y = n; endmodule
