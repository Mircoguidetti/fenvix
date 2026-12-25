module k_expr_event(input clk, input [3:0] a, b, output logic [3:0] q); always @(posedge (clk ^ 1'b0)) q <= a; logic [3:0] r; always @(a or b) r = a & b; endmodule
