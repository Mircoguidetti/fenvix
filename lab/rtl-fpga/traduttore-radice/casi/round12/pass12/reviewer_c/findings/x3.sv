module x3_u #(parameter W = 8)(input clk, input [W-1:0] d, output logic [W-1:0] q, q_1);
  always_ff @(posedge clk) begin q_1 = d; q_1 = q_1 ^ q; end
  always_ff @(posedge clk) q <= q_1 + 1;
endmodule
module x3(input clk, input [7:0] d, output logic [7:0] a, b, output logic [3:0] c, e);
  x3_u u(.clk, .d, .q(a), .q_1(b)); x3_u #(4) u_1(.clk, .d(d[3:0] ^ b[3:0]), .q(c), .q_1(e));
endmodule
