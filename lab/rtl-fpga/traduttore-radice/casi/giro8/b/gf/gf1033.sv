module gf1033(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg signed [0:0] q1, output [7:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  integer w0; always_comb begin w0 = $signed('hd1)&&  a ? (h ==  h) >  (k |  a) : 18 ==  $unsigned(b); w0[c[1:0] +: 1] =  (e <<<  0) +  (PS ^  s3) >>  3; end
  always @(posedge clk) q0 <= w0;
  reg [3:0] m1 [0:7]; always @(posedge clk) begin m1[d[2:0]] <= ~& (f +  d <<<  8); q1 <= m1[h[2:0]] + e; end
  wire signed [2:0] w2 = d <=  {2'(k[c +: 1]), PS, f};
  assign q2 = b;
  logic signed [6:0] r3 = 0;
  always @(posedge clk) begin case (c) 4'd5: begin casez (c) 5'd18, 3: begin r3 <=  signed'(4'(h[29:13])); begin if (~& 4'd13) begin r3[6:6] <=  w2[1:1]; r3 <=  9'((w2 ? e[4:1] :  e) <=  (h &&  /* x */ w2)); end else begin r3 <=  ^ (k[17:11] |  1) !=  c; r3 <=
 ^ b <<  2; end end end 4'b00??: begin begin if ({PS, 8'(f
      +  (k[17:7] ? f :  h))}) begin r3 <=  $unsigned(w2	%  4 // y + z
  ? e :  8'd169); r3 <=   c; end end end 4'd14: begin r3 <=  5'd18 *   d; end default: begin r3[3:2] <=  ~| w2 // y + z
  <  $unsigned('0 <=  a); r3 <=  4'shd; end endcase end -2: begin r3 <=  {PS} >  + k; r3 <=  PI *  /* x */ (32'd3190047550 ^~  w0[20]) <<  // y + z
  2; end -1: begin begin begin if (c[2:2]) begin r3 <= (s3 &&  w0[18]) ^~  w0; r3[6:5] <=  (~| w0[24:13] ? e[6:6] :  g ? c
      :  w0) ===   s3 >=  b <<<  6; end end end end 7: begin case (d[7:5]) 7: begin r3 <=  ~ (a ==  g[c +: 2]); r3[0] <=  +
      f >=  ((9'sh192 ? 19 :  f[12:10]) ? d :  s3); end -3: begin r3 <=  f[8:6] ==  1'd0; end default: begin r3 <=  (33'd678187879 ===  f) >=  d; end endcase r3 <=  s3[2] /  5; end default: begin begin if (h[27:25] ? ~| w2 :  h ||  g[d[3:0]]) begin r3[5:5] <=
       & f[11:11]; end else begin r3 <=  ^ (a ? g ? w0 :  e[4:1] :  w2); end end r3 <=  (a >>  h[13]) *  (w2 <<<  4) ~^  (g ~^  w2); end endcase q3 <= r3 ; end
endmodule
