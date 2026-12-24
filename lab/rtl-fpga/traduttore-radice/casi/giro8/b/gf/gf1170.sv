module gf1170_c2 #(parameter N = 8, parameter signed [5:0] K = 13) (input clk, input signed [8:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x - K; assign v = y - x;
endmodule
module gf1170(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg signed [32:0] q1, output [10:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [3:0] x, input [2:0] y); reg signed [4:0] t; t = $signed(e >>  5) &&  {s3[0:0], a}; t[4:3] <<<= {f, g, s3}; f0 = h -  b; endfunction
  function automatic signed [3:0] f1(input [3:0] x, input [7:0] y); reg signed [4:0] t; t = h[16:11]; begin if ((f ^~  ~& a) <=  ((b &&  b) <=  9'(y))) begin begin if ({h, PU, PU}) begin t =  s3 <  t[0:0] +  9'sh1a9 >>  (e
      !=  t); t =  {a}; end else begin t =  3 >>>  5 // y + z
  ==  g /  2; casez (s3) 3'b?11: begin t =  d[s3 +: 4] >>>  2 ? ~ c :
 c -  (s3 <  d[s3]); end 3'b1?1: begin t =  d ? f :  y; t[2] =  t[4:4] %  16; end 3'd1: begin t =  ! (b %  4'sd5 >>>  6); end default: begin t =  g[11:7]; t[0:0] =  ^	(- c) + 
      (s3 ==  9'sh157); end endcase end end end else begin begin if ({k, 8'(t)}) begin t ^= {4{PU}}; end end end end t =  a	&&  (s3
? g[a +: 2] -  // y + z
  e
:  b); f1 = c ||  '1; endfunction
  reg [7:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 37; else begin if (~& ((c == d) <<<  5)) begin r0[4] <=  d ^  s3; end end
  always @(posedge clk) q0 <= r0;
  reg signed [2:0] w1; always @(*) begin w1 = b ===  ~& (s3 ===  e); begin if (14 ===  ~& PN) begin begin if (f1(w1, f[6])
===  3'b110 -  c ===  (s3 /  7 ? g[c] :  f1(s3, g))) begin w1[2:0] =   $unsigned((a ? 16'd56264 :  7)>  (d !=  b)); w1 -= w1; end end begin if (f &&  b) begin begin if ({h, r0, e[7]}) begin w1 += r0; end end end else begin w1 =  {w1, c, b}; end end end else begin w1 =  ~ (k[12] +  byte'(g[15:1])); end end end
  always @(posedge clk) q1 <= w1;
  wire [7:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf1170_c2 #(.K('h26)) u2 (clk, d, {11'(s3 >>  d >>  9), k, 1'(c)}, z2, v2);
  reg [32:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PU; else r3 <=  PS /  3;
  always @(posedge clk) q3 <= r3;
endmodule
