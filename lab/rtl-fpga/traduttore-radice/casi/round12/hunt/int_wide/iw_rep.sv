module iw_rep(input clk, input we, input [1:0] a, input [7:0] d, output [104:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {{3{32'(m[0]) - 32'(m[1])}}, 9'h1};
endmodule
