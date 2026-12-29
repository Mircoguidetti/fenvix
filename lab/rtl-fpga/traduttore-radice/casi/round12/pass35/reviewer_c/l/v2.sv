module m(input clk, input [3:0] a, output logic [3:0] y = 4'd6); always @(posedge clk) y <= y + a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); wire [3:0] w; m u(clk, a, w); assign y = w ^ 4'd1; endmodule
