module gf1143(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [31:0] q1, output signed [7:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [3:0] x, input [2:0] y); reg [8:0] t; t = 8; begin if ({2'(k), x}) begin t >>= d; end else begin case (s3) -2: begin begin if (signed'((f &&  g) >>  8)) begin t >>= 8 <  d >>>  0; t *= '0 *  // y + z
  g[s3 +: 3] &&  d + 
g; end end begin if (a ==  5'b10111 ~^  + h // y + z
  ? e <=  x
      ^~  int'(x) :  c &  a <<<  0) begin t <<<= 32'b101100101110110110011011100101; end else begin t[7:7] =  {PU} >  (d ==  x >>>  5); t |= k	<  ~& 2'b10 +  d; end end end -2: begin begin t <<<= $unsigned(t[a +: 4] %  7); t =  f[8:5] >=  f; t =  g; end t =  g <  // y + z
  e; end 3'd1: begin t =  + x &  (b ~^  g) <<<  8; end default: begin begin t[4:1] = (9'b100110000 >  16'd30430 ? h:  'h47  ==  g[14:14]) >=  t; t <<= a ? s3 :  20'(11) ? e ? t :  e :  'h5; end end endcase end end t =  5'b11011 &  (3 ? h :  18); t =  x <<<  (y  >  g ^~  12); if ({PS, b, e}) return {y} ? a :  14; return t; endfunction
  reg signed [2:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else case (c) default: begin begin if (+ (s3 ^~  a) >>  6) begin r0 <=  {k, h[28:27]}; case (c[1:0]) 2'd2: begin r0 <=  $unsigned(b) *  (k /  8); end 2'd0: begin r0 <=  s3; r0[1] <=  e[7:6] <= 
      4'd4; end 2'd2: begin r0[2] <=  +
(g ? s3 %  8 :  $unsigned(g[7:6])); r0 <=  4'sh5 ^  (a
      >  d ^~  f0(k[a +: 1], g)); end 7: begin r0 <=  e[d[7:5]]; end default ; endcase end else begin begin r0 <=  & '1 !=  d; r0 <=  ! (& g[15]); r0 <=  ({g, c[2:2]} // y + z
  < 	b % 
2) <<  7; end end end end -2: begin case (d[7:5])  4'd6, 0: begin r0 <=  g[c]; r0 <=  ! d[s3]; end 3'd1: begin r0 <=  2'sh3; end endcase r0 <=  {e}; end -3: begin begin if (f[9:9]) begin casez (s3) 3'b111: begin r0 <=  unsigned'(9); end 3'b110: begin r0 <=  {3{g}}; end 3'b?0?: begin r0 <= (d %   4 ? h :	 a) ~^  '0; r0[0] <=	 ~ (b ? a ||  f :  ! // y + z
  d[7:6]); end default: begin r0 <=  f0(! k[a +: 4], c); end endcase r0 <=  ~ (c[3:3] ==  c[3:3]); end else begin r0 <=  f; begin r0 <=  + (a ===  c); end end end end -2: begin r0 <=  1'b1 <<  0 ~^  (g +  d ||  e); end 5'd15, 0: begin begin if ({8'(b)} >>  ~^ k[31:12] /  1) begin r0 <= // y + z
   c >>>  0 ^~  d[5:1] ? g /* x */ |  b : // y + z
   12
      ? c : /* x */  b; r0 <=  ~| (k *  {e, s3, 11'(a)}); end end end endcase
  always @(posedge clk) q0 <= r0;
  reg signed [3:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 32; else r1 <=  r0;
  always @(posedge clk) q1 <= r1;
  wire signed [19:0] w2 = {PS};
  assign q2 = f ? f0(r0, PI) ? a :  5'sh1d /  3 :
       d;
  reg [31:0] m3 [0:7]; always @(posedge clk) begin m3[d[2:0]] <= 14 <<  5; q3 <= m3[c[2:0]] ; end
endmodule
