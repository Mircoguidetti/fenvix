module io_mul_shift_wire(input clk, input we, input a, input [15:0] d, output [31:0] q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] p = m[0] * m[1]; assign q = p >> 16;
endmodule
