module gf1077_c3 #(parameter N = 4, parameter signed [5:0] K = 10) (input clk, input signed [7:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y - x;
endmodule
module gf1077(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output [12:0] q1, output reg signed [32:0] q2, output [11:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [3:0] x, input [2:0] y); reg [15:0] t; t = (~| c[1] ~^  5 *  x) >>>  1; casex (d[7:5]) 3'bx0?: begin casez (e[1:0] + 1) default: begin begin t >>= ~^
      d[d[7:5]]; end end 3: begin casex (e[1:0] + 1)  3: begin t <<<= (f ? g :  ! s3) >=  (a &&  d &&  y[1:1]); t[6:4] -= {h[27:26], a}
&&  a >>   x[2:2]; end endcase end 1: begin case ({a, b}) default: begin t[10:8] <<<= {PU}	==  x; t ^= s3[2:2] <<  6; end 0: begin t =  c // y + z
  ^~  (e ^~  a) /* x */ ? d :  PU ? & k :  d[6:5]; end 4: begin t =  d; end endcase t[14:13] =  f >>>  9 ? t ? 18 :  a ~^  // y + z
  e :   s3 %  3; end 3: begin t =  a *  (c // y + z
  ? g :  k[28:23]) ? g :  h[13:8]; end endcase casez (c) 4'b???0: begin begin if (5'shd) begin t[12] += - 'h1f6a91d6 |  (s3 &&  {2{h}}); t =  (f ? s3[0] :  t) | 
t[c] /* x */ |  $unsigned(b ? f[d[2:0] +: 4] :  b); end end end 4'b?0?1: begin case (e[1:0] + 1) 4: begin t >>= ('h4dd6103 ===  (PI ||  t)) <<  s3; end 1: begin t =  t5'(f[12] >>>  6); t[6:3] =  t *  (k ^~  h -  b); end 2: begin t =  $unsigned(b *  f) >  c; end 0: begin t >>= x <<  3; t[d[1:0] +: 2] =  $signed((x[c[1:0]] // y + z
  ^~  3'd2) <  y[0:0] /  16); end default: begin t = /* x */  ^ (t5'(a) <=  (k[39:39] // y + z
  &  b)); end endcase end default: begin begin if (~^ (f  <<< 	0) *  t) begin t[14:14] =   {3{1'(byte'(g) >>>  PN)}}; t[15:7] =  f; end end begin if (- y /  5) begin t[15:11] >>= (PN ? f :  {10'(f)})>=  13; t =  {1'(e[4] <<<  s3), PU, y}; end else begin t =  4'b1100 << 
      0 <  f; end end end endcase end 3'b?01: begin begin if (a << 6 <=  g) begin begin if ({a, e, b}  <<  0) begin t =  PS ||  s3 +  f; t[9:5] =  y +  (9'sh7d <<  4); end else begin t =
       {s3[0], e}; t =  signed'(k ? ~ k :  y ^~  32'd611435617); end end begin if ({s3, f} <<  e[c[2:0]] *  y) begin t[15:15] =  2'b11; t >>= ! ((a
? a : // y + z
   t) >=  (d ? b :  y)); end else begin t[13:13] =  t >>  6; t =  y[2:2] >>>  9; end end end else begin t <<<= {PU, 7'(g), 7'(t[d[3:0]])} ===  b +  s3; t ^= &	f; end end casex (c[1:0]) 2'b0?: begin t = /* x */  y[1:1]; case (d[7:5]) 7: begin t =  e[4] ||  10; end default: begin t =  c[3:0]; t =  x[0:0] /* x */ ? f[12] ? c[1:0] :  10 :  y; end endcase end default ; endcase end default: begin t[2] >>>= b; casex (s3) default ; 2: begin t[8] &= (9'd110 >>  PN
<<<  (a >>  4'b10))  -  (c[c[1:0]] ||  f); end endcase end endcase t[8:8] =  y[2]; f0 = x[3] /  5; endfunction
  logic [15:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PS; else r0 <=   h <<  6;
  always @(posedge clk) q0 <= r0;
  wire signed [7:0] w1 = ! $signed(5'b11011);
  assign q1 = b ? s3 :  k[s3 +: 3];
  always @(negedge clk) q2 <= f;
  wire [3:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf1077_c3 #(.N(4), .K(-3)) u3 (clk, c, a ~^  3'sh0 ===  b, z3, v3);
endmodule
