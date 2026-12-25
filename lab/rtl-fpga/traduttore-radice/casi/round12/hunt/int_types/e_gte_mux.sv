module e_gte_mux(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2])) >= 32'(m[3]);
endmodule
