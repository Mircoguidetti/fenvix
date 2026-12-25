module iw_mux(input clk, input we, c, input [1:0] a, input [7:0] d, input [40:0] k, output [80:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {k, c ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]), 8'h5};
endmodule
