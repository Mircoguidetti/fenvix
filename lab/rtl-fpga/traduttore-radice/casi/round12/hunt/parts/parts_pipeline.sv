module parts_pipeline(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] q);
  logic [11:0] x;
  assign x[3:0] = q[3:0] + a[3:0];
  always_comb begin x[7:4] = q[7:4]; if (c) x[7:4] = x[3:0] ^ b[3:0]; end
  assign x[11:8] = x[7:4] + x[3:0];
  always_ff @(posedge clk) q <= x;
endmodule
