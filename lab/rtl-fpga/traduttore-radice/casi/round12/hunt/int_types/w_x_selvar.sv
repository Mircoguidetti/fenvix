module w_x_selvar(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [3:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w[k[4:0] +: 4];
endmodule
