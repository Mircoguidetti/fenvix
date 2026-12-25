module concat_lhs(input clk, input [7:0] a, b, output logic [3:0] x, output logic [7:0] y, output logic z, output logic [7:0] m0);
  logic [7:0] m [0:1];
  always_ff @(posedge clk) begin {z, x, y[6:3]} <= a + b; {m[a[0]], y[0]} <= {b, a[7]}; end
  assign m0 = m[0];
endmodule
