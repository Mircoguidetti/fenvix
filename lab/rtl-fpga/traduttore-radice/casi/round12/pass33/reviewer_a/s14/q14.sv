module t(input clk, input [3:0] a, output logic [3:0] y, output logic r); logic [3:0] q; always_ff @(posedge clk) begin q <= a; y <= $past(q); r <= $rose(q[0]) | $changed(q); end endmodule
