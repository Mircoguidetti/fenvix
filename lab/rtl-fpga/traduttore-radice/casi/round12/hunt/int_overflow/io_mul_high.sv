module io_mul_high(input clk, input we, input a, input [15:0] d, output [15:0] q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] p = m[0] * m[1]; assign q = p[31:16];
endmodule
