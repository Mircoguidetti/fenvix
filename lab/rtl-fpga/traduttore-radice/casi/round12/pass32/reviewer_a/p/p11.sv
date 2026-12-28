// p11 ff with ternary, blocking index
module t(input clk, input [6:0] i, input [99:0] f, output logic q); logic [6:0] k; always @(posedge clk) begin k = i; q <= k < 100 ? f[k] : 1'b0; k = k + 1; end endmodule
