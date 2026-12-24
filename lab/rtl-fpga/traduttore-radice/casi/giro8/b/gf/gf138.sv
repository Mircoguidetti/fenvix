module gf138_c4 #(parameter N = 1, parameter signed [5:0] K = -13) (input clk, input [32:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = K + y;
endmodule
module gf138(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg signed [7:0] q1, output reg [12:0] q2, output signed [31:0] q3, output [11:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [8:0] t; t = k >> 6 ~^  b &&  k; case (e[1:0] + 1) 4: begin t =	 ((g // y + z
  ? d[2:2] :  PS) !=  y) <<  {PU, c, PU}; end default: begin begin begin if (t[d[2:0] +: 4]+  ! d[6:2]) begin t =  (h ? h :  a) >=  y &  e; end end begin if (|	$unsigned(g[8:6])) begin t[d[1:0] +: 4] =
 (~| f[10:8] >  g <<<  // y + z
  h) -  (b &  y &&  g); end else begin t[c[1:0] +: 3] >>>= f -  f[6]; end end t[4:0] += b ===  d ? 8'sh4c :  y[6:0]  !=  ~| a; end end endcase t =  y // y + z
  >  d[s3] |  (h ? - 3'sh0 :  k); if (g ==  (g  &&  b)) return h
<<  1; return t; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[g[10:8]][15:0] <= (b ? f :  8) >>  {PS, PU, s3} ^~  byte'(e[c[2:0]] ~^  d[6:6]); if (b) m0[g[10:8]][31:16] <= (d[s3] <<  0) *  g; end q0 <= m0[s3] + e; end
  reg [31:0] m1 [0:7]; always @(posedge clk) begin m1[s3][15:0] <= s3; q1 <= m1[s3] >>> 1; end
  logic signed [30:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else casez ({a, b})  1: begin r2 <=  g ^~  (k ^  g) <  (b !=  d); r2 <=  (s3[1:1] ^  (a
      ~^  s3)) <  t5'(h[18:4]); end 2'b?0: begin r2[15:11] <=  ~ PU >= 'h0; r2 <=  s3[2:2] %  5; end endcase
  always @(posedge clk) q2 <= r2;
  wire signed [19:0] w3 = d[a +: 3] <=  h !=  b <<<  2 |  ~& g[14] ==  'hd7 <=  g;
  assign q3 = g * 	s3 ==  s3;
  wire [3:0] z4; wire [7:0] v4; assign q4 = {z4, v4};
  gf138_c4 #(.N(2), .K(-7)) u4 (clk, k[s3 +: 4] !=  (r2  &  $signed(h[s3 +: 4])), ~ (~ 32'd3044255690) >>>  w3, z4, v4);
endmodule
