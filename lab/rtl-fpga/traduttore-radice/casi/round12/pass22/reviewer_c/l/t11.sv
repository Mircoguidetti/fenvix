module t11(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] q; always @(posedge clk) begin q = a; y <= q; q = q + 1; end endmodule
