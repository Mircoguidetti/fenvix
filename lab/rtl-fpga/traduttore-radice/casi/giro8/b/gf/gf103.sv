module gf103(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [12:0] q1, output reg signed [31:0] q2, output [7:0] q3, output reg [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [3:0] x, input [7:0] y); reg signed [8:0] t; t = !
(~|	f); t =   | (c[0:0] *  f); f0 = ((2'd0 &  a) >>   8) +  (~| 16'b1010110010111011 ^~  k  &  a); endfunction
  function automatic signed [3:0] f1(input [10:0] x, input [7:0] y); reg signed [15:0] t; t = e  *  (s3 ||  d) ^  (4'sh7 &&  - h); begin t[15:15] -= d <  b; t =  y[1:1]; begin if (e[7] <=  h -  t>  (a &  f) +  e) begin begin if (+ {4{PU}}) begin t =  4'd7; t =  ~^ b; end else begin t =  e[d[7:5]] ==  ($unsigned(g) ? y[d[7:5]] :  8'd68); t <<<= - h >=  y >  - g; end end end end end f1 = t[13:13]	===  c||  16'sh707e; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin m0[s3] <= g ~^  (k /  4 ? b  :  10); q0 <= m0[s3] ; end
  logic [69:0] r1;
  always @(posedge clk) begin r1 <=  e >>>  4 |  {e}; q1 <= r1 + 1; end
  shortint w2; always @(*) begin w2 = {s3}; w2 =	 c[3:0]; end
  always @(posedge clk) q2 <= w2;
  wire signed [35:0] w3 = b -  (a !=  k) >>  // y + z
  & 4'(2'b1);
  assign q3 = 4'(d) >>>  7;
  logic [31:0] r4; always @(posedge clk or negedge rst_n) if (~rst_n) r4 <= PS; else r4 <=  {b};
  always @(posedge clk) q4 <= r4;
endmodule
