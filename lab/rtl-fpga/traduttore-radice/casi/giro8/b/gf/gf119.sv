module gf119(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [32:0] q1, output signed [0:0] q2, output [0:0] q3, output reg [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input signed [2:0] y); reg signed [15:0] t; t = h ? e[0]  !=  a :  b; t =  int'(x ? g // y + z
  :
       a) |  s3; t[1] |= (t ==  '0) <<  2; f0 = h *  h /* x */ <=  ! d; endfunction
  always @(posedge clk) begin : b0 automatic logic [3:0] t0_0 = 19; automatic int t0_1 = (s3 <  g ? k :  a) // y + z
  ? k :  g ~^  a <<  2; automatic logic signed [2:0] t0_2 = a; t0_0 =  b >>>  6 !=  (t0_2 ~^  t0_1); begin t0_2 =  (e -   b) %  2 |  ^ 4'sh6 ===  (k ||  c[2:1]); begin if ((a ? 19 :  d) ===  9'shd0 *  t0_1) begin t0_2 =  f0(c <   3'sh7, $unsigned(e[1]) ? 16 -  b :  32'sh3ef68d4f /* x */ ^~  h); casez ({a, b}) 2'b1?: begin t0_2 =  f[6:3] <=  ~& (g <<<  8); t0_1 =
 d; end default: begin t0_1 =  8 >=  (g ^~  a); t0_0 =  (c ||  a) >  e; end endcase end else begin begin if (t0_1) begin t0_2 =  ^ a; end else begin t0_2 =  $signed(t0_2 ? k :  d) ===  (7 // y + z
  |  '1); t0_2 =  h; end end end end begin if (~ b) begin t0_2 =  4 ? 2 :	 {7'(g)}; t0_1 >>= (t0_1 >>  5) + 
      (t0_0 !=  ^ a); end end end t0_1[17:9] =  f0(h[s3 +: 4], c ? 11 :  t0_2) <<  0; begin if (b >>  3  <<<  9) begin t0_1 =  k <  b; t0_2 =  4'd5 >  ~| g[13] ~^ $unsigned($unsigned(k)); end else begin begin case (s3) 6: begin t0_1 =  c; end default ; endcase begin t0_0[1:1] =  t0_1 -  d[7:7]; t0_2[2] =  -  (b <<<  7 ? k : /* x */  e); end end t0_0 = // y + z
   a ~^  {10'(s3)}; end end q0 <= {e, PU}
|  9'd236 ; end
  byte unsigned r1 = 1;
  always @(posedge clk) begin r1[4:2] <=  ~|  (~| c)&&  20; q1 <= r1 + 1; end
  wire [19:0] w2 = $signed(s3	|  a);
  assign q2 = g ==  k <=  (h &  k);
  wire [2:0] w3 = $signed(! f >  'h28);
  assign q3 = d;
  logic signed [0:0] r4;
  always @(posedge clk) begin begin if (~& ($unsigned(a) &&  (d ||  /* x */ h[d[4:0]]))) begin r4 <=  f // y + z
  ||  -  (k ==  f[c +: 4]); casex (d[7:5]) 3'd3: begin r4 <=  (| e[d[7:5]] === 
      r1)  >>  2; end default: begin r4 <=  c; end endcase end else begin r4 <=  ~^	(f ? 1 :  6); r4 <=  4'b1010; end end q4 <= r4 ; end
endmodule
