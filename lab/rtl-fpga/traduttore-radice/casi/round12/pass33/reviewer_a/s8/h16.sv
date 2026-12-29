module d2(input clk, output logic o = 1'b1); always_ff @(posedge clk) o <= ~o; endmodule
module t(input clk, input [3:0] a, output logic [3:0] y); wire c; d2 u(clk, c); always_ff @(posedge c) y <= y + a; endmodule
