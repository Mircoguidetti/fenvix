module gf1136(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [63:0] q1, output reg [0:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [10:0] x, input [7:0] y); reg [4:0] t; t = (b >>>  8 <  9'd7)
      +  (5'd6 >>> 
      9); casez (d[7:5]) 3'b101: begin begin if (9'(y >  20) %  3'sd2) begin begin if (k ~^  (c <<<  3 ||  c[3:3])) begin t =   g[7:7]; end else begin t[2] =  {f, t, e[3:1]}; t[4:4] =  e[3:3] <=  t[3:2] ? k <=  f &  h[g[4:0]]
      ===  'h1 /* x */ :  b <<  4; end end t[4:4] =  k
<<<   (e[4:1] >  c)	^~  unsigned'('1); end else begin t[4:4] += | a; end end end default: begin casex (s3) 3'b000: begin t |= ~| a; t -= (s3[2:2] ^  g[14]) -  t ^~  (d ^  h)
      <<  8; end 4'd9, 2: begin t[4:4] =  | {PU, f, 12'(f >= 
PU)}; begin t[4:3] <<= 2'sh3 ^  c; t =  (x !=  f
      |  5'd1) >>  9; t[3:3] =  & (x[5:3] ~^  e); end end 3'b1xx: begin t =  {1{g[12]}}; end default ; endcase end endcase f0 = d != PI; endfunction
  function automatic [3:0] f1(input [7:0] x, input [2:0] y); reg signed [4:0] t; t = g; t =  ((x[0] ~^  a)==  k) >>  2; begin if (~|3) begin begin if (^ t) begin t =  b; end else begin begin if (a >  y >  ((3 ===  c) // y + z
  >  int'(k))) begin t =  (9'b100111 >>  k) -  k %  1 ^  ~^ (g >  e); end end begin if (32'd2337364713 /  5 >=   g) begin t[2:1] = & (- /* x */ a) <  |
      'he; t =  ~& s3 <<<  {PS, PU, x[1]} <  {g}; end else begin t =  byte'(h); t[3] += ((e[2]
      |  k) ^  // y + z
  '1)
>>  8; end end end end t =  6 >>>  6; end end f1 = a; endfunction
  logic signed [69:0] w0; always @(*) begin w0 = c >>  9; w0 =  k[39:5] /  5'd9; w0 |= e; end
  always @(posedge clk) q0 <= w0;
  reg signed [47:0] r1;
  always @(posedge clk) begin casez (d[7:5]) 3'b01?: begin r1[44:30] <=  9'd262 *  b || 	| (| d[1:1]); end 3'b00?: begin r1 <=	 d <<  9; r1 <=  (g ===  4'(9'b1100111)) <<  (d ||  k); end default: begin casex (c[1:0]) 2'b?0: begin r1 <=  (f0(c, b) >=  s3 %  5) <<  4; end 2'd0: begin r1 <=   d; r1 <=  {7'($unsigned(s3 ? c :  h[4]))}; end -3: begin begin if ($signed((h[18] <  g) >>  7)) begin r1 <=  s3; r1 <= // y + z
   k[a +: 4]; end end end default: begin begin if (w0 <=  (h <= 
e[7:7]) // y + z
  <<  0) begin r1 <=   ((f &&  a)  ===  g[13] >=  e) <<<  (b !=  k ===  (PU & c)); r1 <=  &(b ^~ 	k
      ? f0(19, 8'sh81) :  ~| a); end else begin r1[20] <=  c; r1 <=
 f ===  b ? - (9'd360 ==  a)	: f -  b +  {5'(f), 2'(w0), s3}; end end r1[c[1:0] +: 3] <=  b; end endcase end endcase q1 <= r1 + 1; end
  reg signed [2:0] w2; always @(*) begin w2 = {k[a +: 3]}; w2 >>>= (('he8 ? k :   h) // y + z
  ^~  g) <<<  2; end
  always @(posedge clk) q2 <= w2;
  logic [0:0] r3;
  always @(posedge clk) begin begin if (h <<<  8) begin r3 <=  {2{9'(s3[1:1])}}; end else begin begin if ({r1, h[23:1]}) begin begin if (+ k %  5) begin r3 <= (19 ? f[d[2:0] +: 3] :  b) ===  9 / 
      5'd9 ===  {f, r1}; end else begin r3 <=  + f[s3 +: 4]; end end r3 <=  ($unsigned(d[c[2:0]]) <  11 <<  7) %  5'd9; end else begin r3 <=  (g >  c) %  4 ~^  {b, d[6:0]}; end end end end q3 <= r3 + 1; end
endmodule
