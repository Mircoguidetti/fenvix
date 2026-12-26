// d2 past in cond
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic [7:0] r; always_ff @(posedge clk) begin r <= a; if (a[0]) g <= $past(a); if (a[0]) h <= r; end endmodule
