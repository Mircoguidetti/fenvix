module gf145(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [32:0] q0, output reg [12:0] q1, output reg [7:0] q2, output reg [12:0] q3, output reg [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [7:0] x, input [2:0] y); reg [8:0] t; t = h; begin if (b<  // y + z
  s3 <=  h[12:7] // y + z
  ^~  /* x */ {3'($unsigned(b)), t, PS}) begin t = // y + z
   | /* x */ (k  ? g :  8'd168); begin case (s3) 4'd3, 2: begin t =  17<  9'she8 ? y :  k[20:17]; end -3: begin t *= h  /  7 /  7 ||  'h6 >>  2 >>  5; t[5] =  (h[30:29] &&  1'sh0	==  f) ===  $unsigned(a) >=  t; end default: begin t[5:2] =   t[4:1] >=  (d[c[2:0]] <=  h ^  a); end endcase end end else begin case (d[7:5]) default ; 4'd8, 2: begin case (e[1:0] + 1)  3: begin t =  y *  & t[6:2]; end 1: begin t =	 {PU, 3'(b)} ? b ==  2'd0 :  f; end 3: begin t =  c[3:3] /  8 !=  s3 ==  (a ? c :  t)  <= 	t; end 0: begin t[0:0] =  (8'sh22 ? '1 >>>  9 :  g[d[3:0]]) <=  h; t[5:5] >>= f[2] >=  $signed(f[a +: 3]); end endcase begin if (g[c]) begin t =  k[8:2] &  d <=  a
      ? a :  b %  1; t[4] += ~^ (~ /* x */ x[7:6])	*  ((b ==  s3[1:0]) <=  y); end end end 3'd6: begin begin if (! (| // y + z
  x)) begin t *= x |  (c ||  d[6:1]); end else begin t[d[1:0] +: 2] &= t <=  c; t -= ^ a; end end begin if (y) begin t >>= b; t[0] =  e[7:7] // y + z
  <=  ^ x; end end end -1: begin t[8:6] =  | g[d[2:0] +: 1] <<  {2'(k), s3[1]}; end endcase end end t =  ((g ^~  k[33]) ==  d) /  1; f0 = (c ^  f[2:0]) <=  (b? k[s3 +: 4] :  h) -  (d<<  h); endfunction
  function automatic [3:0] f1(input [3:0] x, input [7:0] y); reg signed [4:0] t; t = c[2:0] *  (f %  1 <  9); case (d[7:5]) default: begin t[2:1] =  & signed'(k); end -2: begin begin if (f // y + z
  ~^  {d, k[c +: 2]} ^~  ! 5'd0) begin begin if (signed'(f // y + z
  ^  {h, b, x})) begin t[4:0] >>= f <<  (t ? g[14:14] ? 16 :  32'sh3de020f7 :   a); t =  20; end end end end begin if ({s3}) begin begin if ((k ||  h) <<  (y !=  '0 *  k)) begin t >>= (5 === 	d ||  'h39266cb8	^  d) ==  4'd13; t =  g[14] ^~  (k ^~  f); end else begin t *= (x >=  e ||  k /  4'sd5) /  16; end end begin if (t5'(a) %  4'sd5) begin t =  2'd3; t >>>= $signed(k); end else begin t[4:4] &= $unsigned(b) %  3; t <<<= f[c +: 2] ~^  d ^~  f ? $signed(c) :  b <<  1; end end end else begin t =  (c ? f:   a) ^~  t[3:2] >>>  1; end end end -3: begin begin if (f[10:8] |  g
      * s3) begin casez (e[1:0] + 1) 2: begin t =  (f ||  a) +  ((b ? a :  b) // y + z
  <  y); t =  8'd10; end default: begin t[3:1] = /* x */  (s3 &  b) >>>  1 /* x */ >>  12; end endcase t[2:0] =  {4'(33'd8342772052
      ||  PS)}; end end end -1: begin t[4:4] =  t | {s3, t[2:2], PS}; end endcase case (c[1:0])  3'd5, 3: begin begin if ({PU, 2'(s3)} ^  ~ a) begin begin if (+ // y + z
  g[5:2]) begin t[0] =  $unsigned(e); t += s3[1:0]; end else begin t += ({s3, h, g} !=  4'b111) *  h[29:20]; end end end end begin if (| (h &&  c) /  16) begin begin if (a) begin t &= $signed($unsigned($unsigned(k))); t[3:3] -= ~& (~ c); end end end else begin begin if (h) begin t =  - 33'shd9e9a6c7; t[4:0] =  9'(e) <=  a; end else begin t =  20 != 
(16'shd8f8 |  32'sh324b3914); end end t =  h >  c; end end end 3'd0, 2: begin t = // y + z
   ~&  4'(b ==  y); end 2: begin t[1:1] =  ($signed(h) /* x */ &  d ===  '0) >  h[a +: 2]; casex (e[1:0] + 1) 4: begin t =  |  b; end default ; endcase end endcase t ^= e; f1 = int'(17) ==  $unsigned(h) <  d *  // y + z
  a; endfunction
  wire [19:0] w0 = e;
  assign q0 = 9'(3 /* x */ >=  32'sh95a6a595);
  always @(negedge clk) q1 <= 4'b1100;
  always @(negedge clk) q2 <= e;
  int unsigned r3 = 1;
  always @(posedge clk) begin r3 <=  g >=  // y + z
  ((a ^~  f) >  b); q3 <= r3 ^ d; end
  logic signed [30:0] w4; always @* begin w4 = h *  r3 <<  a /* x */ ? 1'sh1 >  (5 ? d :  w0) :   ~& PU ? 11 :  w0; begin if (s3 ^~  (g ^  a)) begin w4 >>= k; end end end
  always @(posedge clk) q4 <= w4;
endmodule
