module int_wire_div8(input clk, input we, input [1:0] a, input [7:0] d, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] diff = 32'(m[0]) - 32'(m[1]);
  wire [31:0] eight = 32'd8;
  assign q = diff / eight;
endmodule
