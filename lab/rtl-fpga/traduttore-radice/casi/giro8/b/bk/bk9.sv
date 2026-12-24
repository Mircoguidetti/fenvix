module bk9(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0_0, output reg [32:0] q0_1, output reg [5:0] c0, output reg [12:0] q1_0, output reg [7:0] q1_1, output reg [0:0] q2_0, output reg [12:0] q2_1);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [32:0] x0_0;
  logic signed [11:0] x0_1 = 0;
  bit signed [9:0] x0_2 = 1;
  function [7:0] fv0(input [7:0] z); fv0 = z + x0_0; endfunction
  always @(posedge clk or negedge rst_n) if (!rst_n) begin x0_0 = 1; x0_1 = 1; x0_2 = 0; q0_0 <= 0; q0_1 <= 1; end else begin x0_0[d[1:0] +: 3] =  (a ^~  f) >  17 ==  (a >>  h !=  s3 /  5'd9); q0_1 <= fv0(b ^~  c >>  d); x0_1[9:9] ^= {g[13]}; q0_0 <= b; end
  bit [5:0] w0; integer wt0; always @* begin wt0 = ^ (k +  (a &&  s3[2])); w0 = ~& b; wt0 =  {b}; casez (d[7:5]) 3'b??0: begin w0 =  a >=  32'd1202677878 <  (s3 ? f *  s3 :  16'sh9122 ^  k); begin if ((b ==  8'b10100111 ? g <=  k :  a) <=  $signed(14)) begin w0 =  f *  h !=  $signed('h368e9eb) ? t5'(7) :  g <<<  d; end end end 3'b0?1: begin casez (e[1:0] + 1) 3: begin casex (e[1:0] + 1) 1: begin wt0 =  a; wt0[9] =  $signed($unsigned(e)); end default: begin wt0[25:24] =  $unsigned(d[d[7:5]] %  7) >=  (g >  k); end endcase w0[4:1] =  $signed(k) ||  - (wt0 -  g); end default: begin w0 =  ((c[0] >=  e) >>>  7) -  ~^ s3; end endcase end 3'b??1: begin begin wt0[11:4] -= s3; begin if (f ==  w0 ==  b) begin w0 <<<= t5'(a !=  k); w0 += w0; end else begin wt0 <<= f >=  d <=  b /  16; w0 =  signed'(wt0) ^~  k; end end end begin if (s3 ===  - f) begin begin if (& (f +  a)) begin wt0 =  a; w0 &= c ==  'h7ac57e89 *  f[11:6] ==  s3; end else begin w0 =  {6'(k[d[2:0] +: 3] ^~  b), s3, k} <=  $signed(b <  PU); w0[5:0] <<<= - d; end end end else begin case (e[1:0] + 1)  0: begin w0 =  20'(1'sh0); wt0 =  + e; end 3: begin wt0 =  + (19 ? w0[3:2] :  32'sh500ab3b4) ||  {10'(b >>  f[12:12]), PU}; wt0[19:13] =  s3 ===  b; end 4: begin wt0[9] =  g >  a ==  h; end endcase wt0 -= (k >=  (h ||  c)) >>>  g; end end end default: begin case (s3) 5: begin w0 &= {k}; begin if ({8'(a), PU, wt0}) begin wt0[22:13] =  $unsigned(b); end end end 4'd9, 3: begin begin if (f[c +: 3] >  (wt0 >=  w0[4:2] >  k)) begin wt0 =  g; end end end 4'd11, 2: begin w0 =  k[21] /  3'sd2; w0 =  $unsigned(0 %  3); end default ; endcase end endcase end
  always @(posedge clk) c0 <= w0;
  reg signed [0:0] x1_0;
  shortint x1_1 = 0;
  reg signed [31:0] x1_2;
  always @(posedge clk) begin begin if (17) begin begin if ((e >>>  2 ? | d :  g[s3 +: 3]) /  5'd9) begin x1_0 += x1_1 ===  (wt0[a +: 4] &  {PS}); end else begin x1_0 =  {4{s3}}; x1_2 ^= g[11:5]; end end x1_1 =  wt0[6:5] ^  x1_0; end else begin x1_0 =  5'd2; end end q1_1 <= x1_2; q1_0 <= (wt0 <=  {k, e}) *  (~& c[3:1] <  {x1_0, h, wt0}); x1_2[d[1:0] +: 2] =  (f[7:6] >  {12'(k[37:34])}) /  5; end
  bit signed [9:0] x2_0 = 0;
  logic [31:0] x2_1 = 1;
  logic [47:0] x2_2;
  always @(negedge clk) begin q2_0 <= (h ? e[2] ~^  h :  16 ^~  wt0[d[4:0]]) >=  (h[26:24] |  e); x2_1[14] =  a %  3 ==  x2_1; x2_2[d[1:0] +: 2] =  {PU, PS, PS}; x2_0[9:8] =  (s3 ||  a) <<<  5; q2_1 <= x2_2; x2_0[2:2] =  (g[9] ^~  a) /  4'sd5 *  (d &  f); end
endmodule
