module int_mul_wire(input clk, input we, input [1:0] a, input [15:0] d, output [15:0] h, output big);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] p = m[0] * m[1];
  assign h = p[31:16];
  assign big = p > 32'(m[2]);
endmodule
