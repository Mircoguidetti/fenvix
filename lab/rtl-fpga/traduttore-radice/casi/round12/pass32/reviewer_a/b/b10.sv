// b10 default port in the top
module t(input clk, input e = 1'b1, input [3:0] a, output logic [3:0] q); logic r = e; always_ff @(posedge clk) begin r <= ~r; if (r) q <= a; end endmodule
