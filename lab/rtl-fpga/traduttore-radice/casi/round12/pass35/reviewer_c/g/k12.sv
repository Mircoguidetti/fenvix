module t(input clk, input [3:0] a, output logic [3:0] y); always_ff @(posedge clk) begin if (a == 0) y <= 'x; else if (a === 4'bx) y <= 1; else y <= a; end endmodule
