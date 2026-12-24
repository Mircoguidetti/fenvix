module gf1076(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [31:0] q1, output reg [12:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input signed [7:0] y); reg signed [15:0] t; t = (5 !=  s3 %  4)/  3'sd2; t[15:12] &= g >>> 	2 !=  ^ (^  e); f0 = ~^ x ^  s3
      >>>  11; endfunction
  function automatic [3:0] f1(input [10:0] x, input signed [2:0] y); reg [15:0] t; t = (g -  9'(f[6:6])) /  3'sd2; t =
       ((PU ||  s3) ^~ 
      c) >>>  7; f1 = y !=  (g ? ~& PN :  e); endfunction
  reg signed [30:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else r0 <=  9'b101011001 +  g[c +: 4];
  always @(posedge clk) q0 <= r0;
  bit [5:0] r1 = 0;
  always @(posedge clk) begin case (d[7:5]) 3'd5: begin r1[4:4] <=  $unsigned(a)
      ^~  (^ h ? f &  h :  f <= 	r0); begin if (- (b ? c :  {PS})) begin r1 <=  $signed(c[1] /  5); r1 <=  f0(12, g); end else begin r1 <=  a >>  2; r1[1] <=   ! (b %  2 <<<  {2{s3[2:2]}}); end end end 4'd10, 2: begin begin if ($unsigned(g >> 
      1) ? e ===  f :  'h18ec59c8) begin r1 <=
 (2'd3 <<  int'(b)) /  1; end else begin begin if ((d[s3] <  14
-  b) <<  /* x */ (f0(h, d) === 
s3<<<  8)) begin r1[5] <=  k /  4 &&  {PS, PS, e[7]}; r1 <=  c <<  18
^~  (g >>>  0
      ~^  b >=  k[35]); end else begin r1 <=  (e // y + z
  ? r0 >>>  1 :  4) ? d :  b <  4'(c); r1 <=
 {e, 10'(f)}; end end end end end default: begin begin if (c *  b /  5'd9 >>  a) begin casez (d[7:5])  3'd0: begin r1 <=  ~ 4'(f[s3 +: 1]) -  // y + z
  ! ('h1
      ~^  a); end 3'b?01: begin r1 <=  ((d[d[7:5]] // y + z
  ? f /* x */ :  c[c[1:0]]) >>  9) * 
      e; r1[2:0] <= // y + z
   {a, a} <  (d >=  1'b1) &  // y + z
  g; end 3'b0?1: begin r1 <=  c >=  d[1]; end endcase casex (e[1:0] + 1) 2: begin r1 <=  {PU, 4'(a)} ^  f0(k[s3 +: 3], a); r1 <=  |
      (d <  g[c] &&  '0); end 1: begin r1 <=  c; r1[1] <=  s3; end 0: begin r1[4:0] <=  unsigned'(r0) &  f1(r0, h[30:30] ~^  r0[17:15]); end default: begin r1[5:5] <=  $signed(b) ? b -  | 9'b11101001 :   a & 
      {PS, PU}; r1 <=  $unsigned(d); end endcase end end end endcase q1 <= r1 ; end
  logic signed [6:0] w2; always_comb begin w2 = ^ (c[0:0] /* x */ !=  h); begin if ($unsigned((c[2:2] ? k :  33'sh558ad597)  +  a)) begin w2[3] =  d %  2; end end w2[3:3] >>= (w2 ^  g) /  7; end
  always @(posedge clk) q2 <= w2;
  reg [15:0] w3; always @* begin w3 = {c, PU, PS}; casez (s3) default: begin w3 &= (g |  a) +  // y + z
  1'd1; w3[c[1:0] +: 2] >>= k ^~ 
      | a; end 3'b???: begin begin if (~ (^ e[6:6]) -   ($signed(a) > 
      g)) begin w3 =  ~^ (w3 >>>  // y + z
  5); w3 =  ~^ (g %  8); end else begin w3 =  2'sh1; end end end -3: begin w3 =  w2[6:3] ~^  // y + z
  (w3 &&  r1) <   (h |  1); w3 =  s3[1:0]; end endcase w3 ^= a ^  t5'(g[s3 +: 2]) >=  (s3 <  15); end
  always @(posedge clk) q3 <= w3;
endmodule
