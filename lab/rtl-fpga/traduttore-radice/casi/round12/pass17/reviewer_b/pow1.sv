// energy of a signal: x has a sign, the sum has not
module pow1(input clk, input rst, input signed [7:0] x, output logic [31:0] acc);
  always_ff @(posedge clk) if (rst) acc <= 0; else acc <= acc + x**2;
endmodule
