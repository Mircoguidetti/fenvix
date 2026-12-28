// a21 quiet with only an event of logic with an if inside a task
module t(input clk, input a, input [15:0] c, output reg [15:0] y); wire w = a & !a; reg [15:0] z; always @(w) begin z = c; z = z + 1; y = z; end endmodule
