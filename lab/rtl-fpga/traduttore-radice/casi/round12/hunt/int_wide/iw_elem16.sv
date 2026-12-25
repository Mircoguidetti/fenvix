module iw_elem16(input clk, input we, input [1:0] a, input [15:0] d, input [40:0] k, output [80:0] q);
  logic [15:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {k, 32'(m[0]) + ~32'(m[1]), 8'h5};
endmodule
