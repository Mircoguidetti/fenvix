module gf2082(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg signed [12:0] q1, output reg [32:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [15:0] r0 = 1;
  always @(posedge clk) begin begin if (k) begin begin if (s3) begin begin if (~^ k) begin r0 <=
 a; r0[4:3] <=  a >  8 +  k; end else begin r0 <=  $unsigned(s3[2:2]); r0 <=  s3 *  g; end end end end r0 <=  ~& (s3 ? b +  f	:  k[18:8]); end else begin r0[14:5] <=  h[3] >  k ? g :  $signed(e[c[2:0]]); end end q0 <= r0 ^ d; end
  reg [30:0] w1; always @(*) begin w1 = 2'b1; w1[26:22] =  c; case (s3) 3'd0: begin w1[25:23] <<= $unsigned(s3 -  k[15:14]) ||  f[s3 +: 2]; w1[5] += s3; end -1: begin w1 =  (d >>>  2 |  d) >>  (a &  s3); casex (c) default: begin begin if (b
      >  (b && 
      9)) begin w1 =  h !=  f[12:7] <=  b >=  {a}; end else begin w1[17] >>>= {f, b, k[d[2:0] +: 3]} ? d /  5 ==  d :  g; end end end 4'b??0x: begin w1 >>>= g[c +: 3] &  w1; w1 =  {s3, h}; end 4'b?11?: begin w1 = ~& r0 <<<  h[d[2:0] +: 3]; end endcase end endcase end
  always @(posedge clk) q1 <= w1;
  bit [5:0] r2;
  always @(posedge clk) begin r2[4:0] <=  ! (w1[a +: 2] >>>  8) -  // y + z
  ((r0 ~^  g[11:5]) ===  /* x */ a); q2 <= r2 ^ d; end
  logic signed [47:0] r3;
  always @(posedge clk) begin r3 <=  byte'(r0 |  a) %  3; q3 <= r3 ^ d; end
endmodule
