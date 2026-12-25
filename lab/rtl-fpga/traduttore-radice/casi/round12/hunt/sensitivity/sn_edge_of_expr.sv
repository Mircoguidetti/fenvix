module sn_edge_of_expr(input clk, input e, input [7:0] d, output logic [7:0] q); logic h; always_ff @(negedge clk) h <= e; always_ff @(posedge (clk & h)) q <= q + d; endmodule
