module gf2062(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [3:0] q1, output reg [12:0] q2, output [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [10:0] x, input signed [7:0] y); reg signed [15:0] t; t = $signed(g[d[3:0]]) >>  6; t[9:6] >>= t %  5; if ((e ^  32'b11110000000000010100001010110 &&  s3) >=  b -  {2{1'(e)}}) return ^ {d, 11'(g), 2'($signed(8))}; return t; endfunction
  always @(negedge clk) q0 <= c *  h;
  bit [5:0] r1;
  always @(posedge clk) begin r1 <=  $unsigned(signed'(c)) >  (g >>>  // y + z
  s3[2:2] &&  k); q1 <= r1 ; end
  always @(negedge clk) q2 <= {10'(4'(h) &&  unsigned'(e)), 2'(s3), PU};
  wire [2:0] w3 = d ===  k;
  assign q3 = k;
endmodule
