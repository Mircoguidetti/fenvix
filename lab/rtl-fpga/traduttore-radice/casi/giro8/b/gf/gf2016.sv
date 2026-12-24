module gf2016(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg signed [12:0] q1, output reg signed [12:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input [2:0] y); reg [4:0] t; t = '0	<<<  5; t =  k; case (e[1:0] + 1) 4: begin t =  a; end 2: begin t =  ^ (e ^~  k); case (d[7:5]) default: begin begin if (~^ (x <<<  8)) begin t =
 f; t <<<= s3; end end t[4] =  ~^ (y[2:2] &&  s3) >>  int'(b); end 2: begin t = c; end 3'd0: begin t =  a <<<  /* x */ (t ^  c[c[1:0]]) ||  // y + z
  (b ? y *  b :  x[10:6]); end 3'd0: begin begin if ((a	? e	^~  d :  y) ~^  y /* x */ <  {1{x}}) begin t[4:3] += (g !=  c[3:3] // y + z
  |  f[10]) <<  b; t[0] =  f; end end begin if ((k && 
      f /* x */ <=  'h6)	<  ({e, 2'(b)} !=  f[6:2])) begin t = // y + z
   f[12:9] %  4; end end end 7: begin t[2] =  c ==  h; end endcase end 2: begin t = // y + z
   (f[12:0] ? 33'b10110100110011011010100000101001
>  y :  f) +  /* x */ (^a>>>  7); t[2:2] =  ^ // y + z
  4'(g); end 1: begin casex ({a, b}) 2'b?1: begin t[4:4] =  s3 /* x */ <= y[1:1]; end default ; endcase t =  y  >=  y; end default: begin t[3:2] =  c; end endcase f0 = e  ? c[3:0] +  a <=  y:  h %  8; endfunction
  shortint r0;
  always @(posedge clk) begin r0[13:11] <=
       $unsigned(e[2:1]); q0 <= r0 ^ d; end
  always @(negedge clk) q1 <= 11 >=  5 ^~  (d ==  b ? r0 *  g :  9'(d[7:7]));
  reg [11:0] w2; always @(*) begin w2 = ($unsigned(b)? s3: /* x */  e) >  1'd0; begin if (8) begin w2 =  + h; end else begin w2 &= | f; begin case ({a, b}) 2: begin w2 =  ^ c; w2[8:2] =  h	!=  e ===  w2; end 2'd1: begin w2 =  f0(byte'(w2) >=  - r0, a <=  {11'(g), h}); w2[9:1] =  a; end default ; endcase end end end w2 *= $signed(f); end
  always @(posedge clk) q2 <= w2;
  always @(posedge clk) begin : b3 automatic logic signed [2:0] t3_0 = | 19; t3_0 =
 g +  ('hfc <=  b); t3_0[2:1] =  ~& (r0	&  PS <=  r0); t3_0[1] ^= e; q3 <= f
/  3'sd2 ; end
endmodule
