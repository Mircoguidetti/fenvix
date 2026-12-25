module t_a(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] x, y; always_ff @(posedge clk) begin {x, y} <= {y, x} + a; if (&a[1:0]) {y[3:0], x[7:4]} <= a; end assign o = x ^ y; endmodule
