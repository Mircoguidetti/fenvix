module t(input clk, input [3:0] a, output logic [3:0] y, output logic o); always @(posedge clk) begin y <= a; o = 0; if (a == y) o = 1; end endmodule
