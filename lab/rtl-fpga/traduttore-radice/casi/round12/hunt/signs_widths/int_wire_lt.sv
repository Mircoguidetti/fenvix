module int_wire_lt(input clk, input we, input [1:0] a, input [7:0] d, output q, output g);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] x = 32'(m[0]) - 32'(m[1]);
  wire [31:0] y = 32'(m[2]) - 32'(m[3]);
  assign q = x < y;
  assign g = x >= y;
endmodule
