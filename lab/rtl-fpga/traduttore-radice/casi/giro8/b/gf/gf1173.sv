module gf1173_c1 #(parameter N = 5, parameter signed [5:0] K = -5) (input clk, input [8:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = x % 5;
endmodule
module gf1173(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output [23:0] q1, output reg signed [7:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [30:0] w0; always @* begin w0 = 1'b1 // y + z
  >  6; w0[17:4] += g[13]; casez (e[1:0] + 1) 1: begin begin if (((f ? c[2:0] :  w0) &&  c[1:0] -  d) -  d) begin begin w0 -= (g[3:3] <=  e[7:1]) <<  (f ? a :  d) ? a <=  a &  (f ^  e) :  9'(~| f); end w0 =  3'd7 <<<  d; end end end 3: begin w0 =  {PS, f[d[2:0] +: 1], k}; w0[23:17] =  {a}; end 3: begin w0 =  (c[3:0] ===  /* x */ g >>>  1) < 	(h &  w0[19:18]); begin w0 =  (k ^  h[31:29])
<  w0; case (d[7:5]) 4: begin w0 <<= ({PS, 7'(s3)} ? ~ 16'shde6a :  {f})
      &&  c >>>  w0[14:5]; w0 =  h[31:3]; end endcase begin w0[22:8] =  t5'(f); end end end endcase end
  always @(posedge clk) q0 <= w0;
  wire [3:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf1173_c1 u1 (clk, f, k, z1, v1);
  reg [6:0] r2;
  always @(posedge clk) begin case ({a, b}) -3: begin begin if (^ (s3[2:2] %  3) <  signed'(g)) begin r2 <=  + (2'b1 >>>  3) ? '1  ? e ^  w0 :  s3 < 	d :  4'(a ===  e[s3]); end end case (c[1:0]) default: begin r2 <=  h / 
4 ~^  PS <  k; begin if (b ? g :  $unsigned({d})) begin r2 <=   s3; end else begin r2 <=  h; r2[3] <=  ~^ (c >>> 	2); end end end 5: begin r2[4:0] <=  9 <=  ({d, b, 7'(b)} >=  (s3 ^~  w0)); end 2: begin begin r2 <=
       !  (w0 /  3); end begin if (a) begin r2 <=  - (^ k |  a); end end end endcase end -2: begin begin if (b %  2 ===  (a && 
      g)) begin r2[0] <= /* x */  (f
      &&  a <<  f[12:5]) +  a; end else begin case (c[1:0]) default: begin r2 <=  c ? w0
:	 c[1:1] ? b |  s3 :  g; r2 <=  k; end -3: begin r2 <=  {f, a, 7'(4'b1 <<<  3 !=  f[3:2])}; end -1: begin r2 <=	 ^ (~| w0[29:27] >=  k); end -1: begin r2[3:2] <=  unsigned'({c}); end endcase end end case ({a, b}) default: begin r2[2] <=  b; end 3'd2, 2: begin begin if ((g[11:3] ? b : /* x */  e[7:4] &  a) >  e[c +: 4]) begin r2 <=  b &&  & (16'd28184 >> 
      g); end else begin r2 <=  e[2]; r2 <=  +
k
      <=  + a; end end end 5: begin r2[3] <=  20; end endcase end -1: begin begin if (byte'((1'd0 ||  a) /  8)) begin r2 <=   {b} >  (b ~^  (s3 || 
      b)); end end end 6: begin r2 <=  g[4] ||  b *  12 <=  e[7:6]; end default: begin r2 <= // y + z
   k[a +: 4] ^  {PS, PU}; end endcase q2 <= r2 ; end
  logic [31:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PU; else casex (c) 4'bx1??: begin r3 <=   + ((h & 
a) >>>  8); case (d[7:5])  4'd7, 0: begin case (e[1:0] + 1) 3: begin r3[25:0] <= // y + z
   g[11:8] ? 9'sh17d &&  /* x */ (k[10] &&  k) :  a; end default ; endcase r3[d[1:0] +: 2] <=  {4{PU}}; end 4'd8, 3: begin r3 <=  $signed({2{r2}}) ^~  (d /* x */ / 
1 &&  w0 >>>  0); begin if ((a <<  8 ? e :  b ==  20) ^~  (16'b11101100110010 ? b :  b)) begin r3 <=  {s3, PU}; end else begin r3[31:25] <=  (e[7:5] >>  4)  +  (c &  b ^  b); end end end 3'd2: begin begin if ((13 <=  g >=  ~& a) %  3) begin r3 <=  unsigned'(c[0] %  2) <  h[c +: 3]; end else begin r3 <=  ! 1'sh1; r3 <=  $signed(f[s3 +: 3]) /  4'sd5 ^  /* x */ 5'b11011; end end end 4'd9, 2: begin r3[25] <=  {h, PS, PS}; casez (c[1:0]) default ; 2'b?0: begin r3 <=  {k[32:7], 1'(^ (1'd1 ? s3 :  r2))}; end 2'b0?: begin r3 <=  - (~ a ? h :  ! // y + z
  10); r3 <= /* x */  ($signed(a) ||  s3) +  (d <<<  6); end endcase end endcase end 4'b01??: begin r3[c[1:0] +: 3] <=  r2; r3[22] <= // y + z
   ('h7 >  s3|  s3) ===  (r2 &&  g &&  d[s3 +: 1] <<  5'd30); end 4'b0110: begin r3 <=  e; r3 <=  {h}
<<<  $signed(f); end 4'd1: begin r3 <=  (g <=  s3 |  a <<  6) % 8; r3[14:11] <= ^ c[c[1:0]]; end default ; endcase
  always @(posedge clk) q3 <= r3;
endmodule
