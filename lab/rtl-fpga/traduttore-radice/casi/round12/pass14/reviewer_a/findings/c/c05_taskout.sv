module t(input clk, input [7:0] d, input [2:0] a, output logic [7:0] m[8]); task automatic f(input [7:0] x, output [7:0] y); y = x+1; endtask always @(posedge clk) f(d, m[a+1]); endmodule
