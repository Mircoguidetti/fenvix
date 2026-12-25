module w_x_ltw(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  wire [31:0] v = 32'(m[3]) - 32'(m[2]);
  assign q = w < v;
endmodule
