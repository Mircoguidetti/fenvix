module gf137(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg signed [32:0] q1, output reg [3:0] q2, output reg signed [3:0] q3, output [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input [2:0] y); reg signed [8:0] t; t = (15 /  4'sd5 ? 32'b10110000111101010001000011101 && 	k[15:13] :  $signed(e)) /  3'sd2; t >>>= 12; f0 = {f[s3 +: 3], 12'(15), a} !=  ^ f[12:10]; endfunction
  always @(posedge clk) begin : b0 automatic byte t0_0 = a >=  s3 // y + z
  >  (h ? s3 :  b) >=  (c !=  a); automatic logic [3:0] t0_1 = 9'((10 != 	e) >=  {g, e}); begin if (f) begin t0_0[6:5] =  {h, 7'((t0_1 |  a) & 
6)}; t0_1[3:2] <<<= {PU, a, t0_0}; end else begin t0_1 =  k; end end t0_1 = // y + z
   t0_0 &  (b &  b) >=  t0_0[s3]; t0_0 -= t0_1[c[1:0]]; q0 <= {PS} ==  s3 ; end
  logic [11:0] r1;
  always @(posedge clk) begin r1 <=  ~| ({s3, s3, 11'(d)} ~^ 
      {6'(e), 6'(g)}); q1 <= r1 ; end
  logic [69:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else casez (c) 4'b10?1: begin case (s3) 0: begin r2[44:6] <=  s3 *  /* x */ ((4 +  e) *  & f); end 3'd4: begin case (c[1:0]) -2: begin r2 <=  ~^ c
%  5'd9 <<< 	6; r2 <=  b ~^  c || 	g >=  d &  g; end 2: begin r2 <=  6 >>>  c; end 0: begin r2 <=  a; r2[67:3] <=  h[g[4:0]]; end 3'd3, 0: begin r2[c[1:0] +: 3] <=  (h ? a <<  7	:  9'(b))  ===  (| 1'd1 ? d[d[7:5]] :  s3 >=  b); r2 <=  r1	||  & /* x */ (b >>>  // y + z
  7); end default: begin r2 <=  ({f[10:5], c, b} >=  f) <<<  3; end endcase end -3: begin case (c[1:0]) 4: begin r2 <= '1 &&  e[5:5]; r2[25:14] <=  s3 ===  (h ||  a); end default: begin r2[20] <=  unsigned'(k); r2[29:19] <=	 s3[1:0]	? c !=  h ? 14 :  b +  s3 :  r1[4]; end endcase r2[13] <=  'h1f2475a3; end 3'd4: begin r2[c[1:0] +: 1] <=  ^ (e &  e[6:6]); end endcase end default: begin begin r2[c[1:0] +: 1] <=
 d; casex (d[7:5]) 4'd2, 3: begin r2[64:1] <=
 b >=  b; r2 <=
       ^ (4'd14	!=  d); end 3'b011: begin r2 <=  ! f ^  h; end 3'b?x1: begin r2[61:43] <=  t5'(f); end default: begin r2[46] <=	 (a ^  d) -  ('1 %  4'sd5 &&  k <<  2); end endcase begin if (b) begin r2 <=  (6 ~^  16) %  3 &&  f +  d; r2 <=
       r1; end end end end endcase
  always @(posedge clk) q2 <= r2;
  reg [15:0] m3 [0:7]; always @(posedge clk) begin if (r1) m3[d[2:0]] <= d[7:7]; q3 <= m3[c[2:0]] >>> 1; end
  wire [7:0] w4 = ^ e[0] <  d;
  assign q4 = - h;
endmodule
