module so_decl_forward(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] y; logic [7:0] x = 3; initial y = x; always @(posedge clk) begin q <= y; y <= x; x <= a; end endmodule
