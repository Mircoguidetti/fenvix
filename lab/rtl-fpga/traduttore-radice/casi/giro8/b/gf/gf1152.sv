module gf1152_c3 #(parameter N = 4, parameter signed [5:0] K = 8) (input clk, input signed [3:0] x, input signed [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = x % 5;
endmodule
module gf1152(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg signed [0:0] q1, output reg [7:0] q2, output [10:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [3:0] x, input signed [2:0] y); reg signed [15:0] t; t = k; casez (d[7:5]) 3'b111: begin begin if (t <  h ? c :  6 /  5'd9) begin t =  {h, PU}; end end end 3'b?1?: begin begin if ((k[27:27] >>  g) %  1) begin t =  e[s3 +: 2] <  (& e[1]|  g); t =  g; end end end default: begin begin begin if (13 *  t[6:3]) begin t[c[1:0] +: 3] <<= y[0]; end else begin t += (h[d[4:0]] !=  a ||  f[11:11]) >=  {8'(b // y + z
  ? g :   s3)}; end end end t[14:14] =  s3[2:2]
      <<  (16'sh5ad7 <=  d <<  3); end endcase if (e <  k) return signed'(~ (g	||  c)); return t; endfunction
  always @(negedge clk) q0 <= {e} >>  1;
  logic signed [47:0] r1;
  always @(posedge clk) begin begin if ($signed(a)) begin casez ({a, b}) 2'b00: begin begin if (g[14:14]) begin r1[44:16] <=  | (f? e :  h); r1 <=  c[3:0]; end end begin if (k <<  7) begin r1[13:10] <=   b ? k :  c; r1 <=  (b <=  e) >>  7 |  ~& 16 // y + z
  <=  (f | e); end end end -2: begin r1[d[1:0] +: 3] <=  a ? s3[1:1] *  s3 ||  (a ? h  :  c) :  {4{e}}; r1[20:10] <=  3'd2 ==  (d ||  s3) *  b; end default: begin r1[46:19] <= ~| (d >>>  g) ? !
      (~ 3'd2):  d[7:7] /  7; end endcase r1 <=  a +  6; end else begin r1[12] <=  (a >  b	? h[d[4:0]] :  s3) /  2; begin casex (e[1:0] + 1) 1: begin r1 <=  (f |  c<<   f) / 
3'sd2; r1 <=  | (g ^~  a ? d :  - d); end 0: begin r1[19:17] <=  9'(g) |  5'b11; end 1: begin r1 <=  s3 ? k /  7 |  c[3:1] :  unsigned'(s3 >  b); r1 <=  {PU, d[3:2]}; end default: begin r1 <=  ! b; r1 <=  a
>>>  5; end endcase end end end q1 <= r1 + 1; end
  reg [31:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 1; else begin if ((g |  c) ^  - c) begin begin if (d <<<  a |  h) begin begin r2 <=  ! (! r1
      ==  - c); r2 <=  | (b >=  (g /* x */ ^  g[a +: 1])); r2 <=  d +   (d[6] ~^ 	d) ? 7 /* x */ :  f0(int'(a), s3 ^  g); end r2 <=  r1; end end end else begin begin if (e[5:2]) begin r2[30:9] <=  {3{h}} >=  r1; end else begin r2 <=  r1 >=  | a  %  3; r2[c[1:0] +: 1] <=  int'({PU} ~^  g +  k); end end begin if ((9 &&  d) >>  // y + z
  0>= 
f /  16) begin begin if (a >>>  7) begin r2 <=  (s3 ? a :  ~& a) <  // y + z
  b; end end case (d[7:5]) 5: begin r2 <=  ~&  r1[d[2:0] +: 4] * 	9'b111111010 // y + z
  <<  2; end 3'd2: begin r2 <=  g; r2 <=  ((c[2:2] >  c) +  c) %  4'sd5; end 3'd6: begin r2 <=  k *  b %  1; r2 <=  (s3 >=  e[3:1]) >>  (a ^  a) &  ~& c; end default: begin r2[22:17] <=  a; end endcase end end end end
  always @(posedge clk) q2 <= r2;
  wire [7:0] z3; wire [2:0] v3; assign q3 = {z3, v3};
  gf1152_c3 u3 (clk, d	&&  b <<  d !=  h[d[4:0]] -  c, c // y + z
  & 
      h <  (f === 	c), z3, v3);
endmodule
