module gf1106(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [31:0] q1, output reg [32:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [7:0] x, input [7:0] y); reg [15:0] t; t = (b &&  /* x */ t) <=  (c | 	2'b11 <=  k); begin if ((h[19:14] ||  s3) !=  + f
^~  0 /  7) begin t =  (a &&  e <<  5) +  (d ^~  b); end end case (e[1:0] + 1) default: begin t =   (y >=  e) <<  e; end 4: begin case (d[7:5]) default ; 3'd7: begin t -= PI; end 3'd3: begin t =	 f[11:7] ? k ^~  k ? '0 %  7 :
 16'sh6257 :  h
~^  x; end 3: begin begin if (d /* x */ |  & (d ||  g)) begin t = /* x */  s3[2] >>>  ~ e; t <<= e[6:1] <=  x[7:7] *  a; end else begin t[14] = /* x */  (s3 &  (h ~^  t)) %  3; end end begin if ({11'(k), x}) begin t =  ({2{PS}} |  $signed(b)) &  b; end end end endcase case (c[1:0]) 2'd0: begin t ^= e[2:0]; end endcase end 3: begin t <<<= int'(g) >>  6; end endcase begin if (g) begin begin if (f) begin t[15:14] =  ({k, 9'(5'd30), t} >  {c, e, x[7:7]}) <<<  1; t[9] &= a; end else begin t = /* x */  t[12:5]; t =
       (s3!=  {10'(c[2:2]), PS})	>>> {PS, 4'(33'd5956818723), 1'(k)} /  4'sd5; end end end else begin t[2:1] =  e ? d :   f ? f[s3 +: 1] ? d :  g:  t ? f[a +: 2] :  c; begin if (g===  $unsigned(2 %  16)) begin t[13:9] =  g[0:0]; end end end end if (+ 14) return (a ? signed'(9) :  33'sh6106194d) !=  int'({c, f}); return t; endfunction
  function automatic [3:0] f1(input signed [10:0] x, input signed [2:0] y); reg [4:0] t; t = a <<<  2; begin if (h ? g :  (e &  h) <<<  y) begin t =  ^ (h||  h); t =  g +  b; end else begin begin if ((a <<<  2) %  5'd9) begin case (e[1:0] + 1)  4: begin t[4:2] =  3'sh1 >>  5 ~^  {c, c} ? 14 -  t ^~  d[c[2:0]] :  a; t =   ('h4 ? d[4:4] :  s3)~^  // y + z
  h[a +: 1] +  g ~^ 	x <=  a; end 4: begin t =  h %  5 >  d[a +: 1]; t[4:2] &= - g *  & b; end 2: begin t =  g; t ^= byte'(c); end endcase t[3] =  & /* x */ h; end else begin casez (c) default: begin t[2:1] =  $unsigned(20); t[3] |= y >>>  3; end 4'b01?1: begin t =  $signed(16 == 
g +  k); end 4'b11?1: begin t =  y ||  (x[5:1] ? f :  h[d[4:0]] +  9'sh1f7); t =  a +  (b +  d &  s3); end 6: begin t =  a; end 4'b100?: begin t =  {a, 3'(x[a +: 3]), s3} >>   9; t >>= e[4:0]; end endcase end end begin if (^ h >>  3) begin begin if (d[c[2:0]]) begin t =  - 0; t[3:2] =  ~^ 16'b1110010111100100 // y + z
  ==  /* x */ (|
      PS ===  16'd50616); end end t[4:4] += $unsigned(b +  $unsigned(x)); end end end end if (k[35:21] ==  b ||  /* x */ (f ||  e[d[7:5]]) >=  ~& g[15:7]) return 9'(x[7:6]); return t; endfunction
  reg [6:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 1; else r0 <=  {11'((c ? e :  b) !=  a), PU, 3'(d)};
  always @(posedge clk) q0 <= r0;
  reg signed [69:0] w1; always @(*) begin w1 = k; begin w1 =   (+ r0 ^~  a) ===  1'sh0; end w1 =  c; end
  always @(posedge clk) q1 <= w1;
  bit signed [9:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else r2 <=	 c /* x */ *  d <<<  2 |  byte'(b) -  16'b10010011000;
  always @(posedge clk) q2 <= r2;
  logic signed [6:0] w3; always_comb begin w3 = h !=  // y + z
  d ? d :
       b |  {2{1'(s3)}}; casex (d[7:5]) default: begin w3 =  w1 >>  4; end 3'bxx?: begin w3 >>= 2'd1; end 3'b01x: begin w3[5:5] =
 ($unsigned(b) !=  13) >>>  /* x */ ('h9cc5b16 <  k *  32'b11010010001100001011110000010); w3 =  f0(w1, d); end 3'b0?0: begin w3 =  $signed(d); end endcase end
  always @(posedge clk) q3 <= w3;
endmodule
