module a6(input clk, input [3:0] a, output logic [3:0] q, output [3:0] w); logic [3:0] e; initial begin e = 3; e <= 4; end assign w = e; always_ff @(posedge clk) begin q <= e + a; end endmodule
