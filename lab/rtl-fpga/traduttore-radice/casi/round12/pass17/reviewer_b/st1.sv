// the bits of a byte in reverse order (CRC, SPI), in a wider register
module st1(input clk, input [7:0] b, output [15:0] y, output [15:0] z, output logic [15:0] r, output [15:0] c, output [15:0] t, output [15:0] k, output [15:0] o);
  typedef logic [7:0] byte_t;
  wire [7:0] rev = 8'({<<{b}});        // same width
  assign y = rev;                       // the right value
  assign z = 8'({<<{b}});              // standard: 8 bits, then zeros in front
  always_ff @(posedge clk) r <= byte_t'({<<{b}});
  assign c = {8'h00, 8'({<<{b}})};
  assign t = 8'({<<{b}}) + 16'd0;
  function automatic byte_t f(input byte_t x); return byte_t'({<<{x}}); endfunction
  assign k = f(b);
  assign o = b[0] ? 8'({<<{b}}) : 8'd0;
endmodule
