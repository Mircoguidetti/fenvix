module gf2005(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg signed [32:0] q1, output reg [7:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [69:0] w0; always @(*) begin w0 = c +  (h | 
g) ? f
      :  k >  k; casez (e[1:0] + 1) 3: begin casez (d[7:5]) 3'b?10: begin w0 =  h <  $unsigned(e); begin if (a) begin w0 >>= (f[3:1] ? g	~^  c :  2'sh1) /* x */ ? c :  - // y + z
  c; w0 += + (~ (! /* x */ s3)); end end end 4'd2, 3: begin case (e[1:0] + 1) 0: begin w0 = (a /  3 |  w0) ==  b /  3 <<<  3; w0 *= g; end 0: begin w0[65] =  ~& f	*  (b -  (8'b1000001 &  b)); end 4: begin w0 =  + s3[0:0] ~^  4'(e); end 3: begin w0 =  f[5]; w0 =	 {2{a}} +  // y + z
  d; end endcase end 3'b???: begin w0 =  {4{b}} /  5 <=  (| PS >  h *  k[30:19]); case (c) default: begin w0[41:19] =  g ^  PU; end 5: begin w0 |= (h ||  a) >  c -  e
      >>  (k[24:5] &&  19); w0 =  (19 ? a :  f)
      ? (k[29:1] &&  b) >  h *  s3[0:0] :  $signed(g); end 4'd10: begin w0[41:0] =  $unsigned(b >  2); w0[c[1:0] +: 4] *= ~| 14 |  (- 1'b1 /* x */ ? g :  + e); end endcase end default: begin w0[64:36] =  f /  1; end endcase end 0: begin begin if ({w0, 10'(e), s3}) begin w0 =  5'd31
      |  f; w0[6] =  w0  ||  g ^ d; end else begin w0 ^= 20'(d) ^~ 
a; end end begin if ({c, a, w0}) begin w0 = // y + z
   (9'b1011010 ? c ~^  'hca :  e[c +: 3] /* x */ ==  2'd1)	<=  ~^ g; end end end default: begin begin if ((16 <  /* x */ c &&  e) *  (c[0] /  5)) begin begin if (h |  (w0[d[2:0] +: 2] ? d  :  h) /  5'd9) begin w0[d[1:0] +: 2] =  w0; end end end else begin w0[33:20] =  (b /  16 |  f[10:9]) ~^  h; end end begin if (t5'(w0 |  (w0  &&   a))) begin w0[53:24] |= b /* x */ <<< 	1 <<  4; end else begin casez (c[1:0]) 2'd2: begin w0 |= signed'(PU); w0 =
       ! (b <=  17 >  (g >=  g)); end 2'b0?: begin w0 ^= ~^ (g ? k[c +: 3] :  h) ? f ? f >>>  4 :  w0[s3 +: 3] :  - (g ? a :  b); end 2'b0?: begin w0[57:52] =  (a
&&  PI &&  h) !=  s3; w0[30] -= + $unsigned(1'sh0 %  5'd9); end 2'b?0: begin w0 &= $signed(14); w0[56:13] =  +	(| k) ===  (a & 	g[15:2]) <<  d; end default: begin w0 = /* x */  g; w0 ^= s3 +  (s3 ===  // y + z
  h) ? 5'd6 :  k; end endcase end end end endcase begin if ((| '1 >  /* x */ g)	>> 
      (a /* x */ >>>   0)) begin w0[69:27] =  b  ^~  s3; w0[c[1:0] +: 4] += (^ d	!=  1'sh1) %  5'd9; end end end
  always @(posedge clk) q0 <= w0;
  always @(negedge clk) q1 <= $unsigned(c
      ^ h) ? '0 !=  h[7:5] +  5'sh4	:  f[4:3];
  logic [31:0] w2; always @(*) begin w2 = a &  e; w2 = // y + z
   b /* x */ %  5 ^ 
e[d[2:0] +: 4]; end
  always @(posedge clk) q2 <= w2;
  logic [2:0] w3; always @* begin w3 = c <<<  g; w3 =  (16'shba08 &&  e[0:0] <<<  4) ===  /* x */ w2; begin if (16'shd8a4>>  7) begin begin begin if ((9'sh187 ||  d == 
w0[58:13]) +  (2'sh0 &  f ~^  b)) begin w3[2:1] =  w2[31] <<  5; end end end begin w3[2:0] -= c
>  ~| w0[s3 +: 1] ? b :  d ? f[a +: 2] :  a; casez (s3) 4'd3, 2: begin w3 =  w3; w3 =  (d %  7 /* x */ ? g
      :  b +  8'd246)
===  k; end 3'b?00: begin w3 ^= e&&  f >>>  e; w3 =  unsigned'(f); end default: begin w3 =  c ^  unsigned'(w3) ? d ? w0 :  1 :	 b -  2
      ? 1'sh0 :  h; end endcase w3 =  {a}; end end end end
  always @(posedge clk) q3 <= w3;
endmodule
