module gf1186_c2 #(parameter N = 5, parameter signed [5:0] K = 5) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = ~y;
endmodule
module gf1186(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [12:0] q0, output reg [63:0] q1, output [35:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input signed [2:0] y); reg signed [15:0] t; t = $unsigned(a >  b -  g); t =  s3 -  (d ~^  t); begin if ($signed(d)) begin t[5] =  ~ $signed(h); end else begin t =  k ~^ 
{PU}; t[15:14] =  ({4{11'(e)}} ===  (e[d[7:5]] ~^  t[14:8])) +  s3[2:1] /  5; end end f0 = g; endfunction
  wire signed [35:0] w0 = f;
  assign q0 = e[5:3] <<  1;
  reg [3:0] m1 [0:7]; always @(posedge clk) begin m1[s3][1:0] <= (k &&  k &&  b <<<  9) %  5'd9; q1 <= m1[c[2:0]] >>> 1; end
  wire [15:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf1186_c2 #(.K(33'd5142056112)) u2 (clk, (a ===  {2{PU}}) -  (a ===   k), f -  // y + z
  a, z2, v2);
  always @(posedge clk) begin : b3 automatic logic [6:0] t3_0 = {w0, w0, PS}; automatic logic [6:0] t3_1 = '0 |  9'd488; case (s3)  -2: begin t3_0 =  18 !=  (c
      != 
~ s3); end 3'd7: begin begin if (s3 |  & t3_1	? g + 
      g <<  20 :  c) begin t3_1 =  e ? d :  11 ? t3_1 :  w0[13:3] >=  a; end else begin t3_0 &= h; t3_1 ^= 4'(t3_1) &  (! h // y + z
  &  b); end end casez (c) default: begin t3_0 >>= ^ b; casex ({a, b}) 2'b10: begin t3_0[6:5] =  t3_0[6:4]
<  e; t3_1[1:0] ^= e; end 2'b1x: begin t3_0 = $unsigned(g[3]); end default ; endcase end 4'd9: begin t3_1 =
 (e ===  'h5) +  s3  || 
f0(h[24:21], t3_0 <=  t3_1); begin t3_0 =  h +  (t3_0[5:2] ^  8'd122) ? h :  e /  2; end end 4'b010?: begin t3_0 <<<= '1 ~^  c[3]; begin if (byte'(b)) begin t3_1[4] =  c <=  & w0; end end end 4'b?10?: begin t3_0 =  f0($unsigned(c), 16'd56476 *  d); end 4'b0010: begin case (s3) default: begin t3_1 =  k[14]&&  k ||  d[7:7] >> 
      6; t3_0 -= byte'(16'b1010111100100001); end 5: begin t3_0 =  g; t3_1 =  (4'sh3 <=  b) >>>  4; end endcase begin t3_1 =  $unsigned(9'('he1)); t3_1 <<= b; t3_1[0:0] =  $unsigned(w0 <<  b); end end endcase end 3'd6: begin t3_1[5:1] =	 (a <<<  t3_1) -  // y + z
  a >>  4; end endcase t3_0 =  f0(~ t3_0, h &&  32'b11001101011100000100100001001011); q3 <= 'h1 ? s3 ^  b >  3'sh3 :  PI ^  g ; end
endmodule
