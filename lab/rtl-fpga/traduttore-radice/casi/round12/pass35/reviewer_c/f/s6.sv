module t(input clk, input [3:0] a, input [1:0] i, j, output logic [3:0] y); logic [3:0] r; logic [3:0] l; always_latch if (i[0]) l = r; always @(posedge clk) begin r = a; y <= l; end endmodule
