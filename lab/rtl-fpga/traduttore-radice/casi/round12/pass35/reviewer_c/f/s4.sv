module s(input [3:0] a, output [3:0] y); assign y = a + 1; endmodule
module t(input clk, input [3:0] a, input [1:0] i, j, output logic [3:0] y); logic [3:0] m[4]; wire [3:0] w; s u(m[j], w); always @(posedge clk) begin m[i] = a; y <= w; end endmodule
