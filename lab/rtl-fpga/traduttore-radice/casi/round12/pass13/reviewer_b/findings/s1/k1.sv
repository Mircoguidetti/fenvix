module k1(input clk, input [3:0] a, output logic [3:0] x, y, q); logic [3:0] e; initial begin e = 1; e <= 2; x = e; end initial y = e; always_ff @(posedge clk) begin q <= e; e <= e + a; end endmodule
