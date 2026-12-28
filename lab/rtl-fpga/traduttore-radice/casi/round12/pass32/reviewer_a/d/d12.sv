// d12 array in an initial with a loop
module s(input clk, input [3:0] a, output reg [3:0] q [0:1]); always @(posedge clk) q[a[0]] <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y, z); logic [3:0] w [0:1]; initial for (int i = 0; i < 2; i++) w[i] = i + 4; s u(.clk(clk), .a(a), .q(w)); assign y = w[0]; assign z = w[1]; endmodule
