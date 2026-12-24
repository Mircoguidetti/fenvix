module gf1023(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [7:0] q1, output reg [31:0] q2, output [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [3:0] x, input signed [2:0] y); reg [15:0] t; t = {x}; t[5] =  g[12:12] >  (d &  d); if (c) return ! (s3	!=  k[30:6]); return t; endfunction
  t5 w0; always @(*) begin w0 = ~&	{g, d, d}; w0 ^= ~^ (PI &&  b)  ==  (c === 
      (b &&  f)); w0 =  {PS, PS}; end
  always @(posedge clk) q0 <= w0;
  reg [11:0] w1; always_comb begin w1 = ~| e; w1 =  $unsigned(d |  32'd3755114045) ~^  a; end
  always @(posedge clk) q1 <= w1;
  logic [30:0] r2;
  always @(posedge clk) begin begin if (b) begin r2 <=  (e[5:1] <=  s3) +  $unsigned(w0[4:4]); end else begin r2 <=  t5'(d <=  k[d[2:0] +: 1]); r2 <=  (w0[4] ? b ==  f :  k) %  2; end end q2 <= r2 ; end
  wire signed [7:0] w3 = d;
  assign q3 = w0;
endmodule
