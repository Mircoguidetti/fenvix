// pa2 past en
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic [7:0] q1; always_ff @(posedge clk) begin g <= $past(a,1,a[0]); if (a[0]) q1 <= a; h <= q1; end endmodule
