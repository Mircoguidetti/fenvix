module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] v; always @(a or v) begin v = a; y = v + 1; end endmodule
