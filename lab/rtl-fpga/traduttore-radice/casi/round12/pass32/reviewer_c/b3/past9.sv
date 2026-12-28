module t(input clk, input [3:0] a, output logic o, p, q); logic [3:0] r = 4'd5; always_ff @(posedge clk) begin r <= a; o <= $changed(r); p <= $stable(r); q <= $fell(r[2]); end endmodule
