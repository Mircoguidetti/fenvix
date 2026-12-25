module k_div(input clk, input [7:0] d, output logic q, output logic [7:0] r, s); always_ff @(posedge clk) q <= ~q; always_ff @(posedge q) r <= d + r; always_ff @(negedge q) s <= r; endmodule
