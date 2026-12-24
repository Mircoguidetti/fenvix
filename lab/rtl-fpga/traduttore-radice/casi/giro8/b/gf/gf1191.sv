module gf1191(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg [0:0] q1, output reg [7:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input [7:0] y); reg signed [15:0] t; t = e[c[2:0]]; begin t &= ({t, a, PS} ? t[c] :  h ===  13) <<  2; begin t &= x[8:8] & g[c]; t[14:14] *= t &&  y; end t[3] = ~^ /* x */ (x ^~  c) ? 5'b1010 |  h[24:3] <= 
      x :  {e, c, k}; end begin if ($signed(h // y + z
  ==  h[29:25]) <<<  /* x */ 8) begin t[13:11] = e[3:3] *  a; t = /* x */  ~& (y[7:3] |  /* x */ $unsigned(a)); end end if (k) return -	8'b111101 <<<  9; return t; endfunction
  function automatic [9:0] f1(input [3:0] x, input signed [2:0] y); reg [4:0] t; t = g <  {y}; casez (d[7:5]) default: begin begin if (a >>  3 ===  (d[2] !=  x
>>  3'd0)) begin t[3] =  (y &&  c) >>  6; end else begin begin t =  h &  x > 
(g /* x */ <=  e); end end end t[4] -= y ^  y &  s3; end 3'b1?1: begin t[3:3] =  a; end endcase f1 = {f, a, y} ^~ 
      t[0]; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [47:0] t0_0 = (c[c[1:0]] |  (a
      ||  c)) >>>  3; t0_0 =  ~| f; casex (c) default ; 4'bx10?: begin t0_0 &= (k[s3 +: 3] ? signed'(c[3:3]) :  3'sh0) // y + z
  <<<  6; end 4'b?0?x: begin t0_0 =  a >=  (32'b11100100101100100000110011100110 ? d[7:7] :  e) ? d ? g ^   c :  s3 :  b <<  6; t0_0 = /* x */  {PU, f[a +: 3]}; end 4'bx?x?: begin t0_0[d[1:0] +: 2] =  d; end 4'bx000: begin t0_0 =  $signed({4{2'(c)}})%  1; end endcase q0 <= f  >>  1 ; end
  logic [11:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else r1[9:7] <=  (12 ===  h) /  5'd9;
  always @(posedge clk) q1 <= r1;
  reg signed [15:0] m2 [0:7]; always @(posedge clk) begin m2[d[2:0]][7:0] <= ~| (a <=  a ? d ? 12 :  g :  h); q2 <= m2[c[2:0]] >>> 1; end
  reg [7:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[s3][3:0] <= r1; if (b) m3[s3][7:4] <= d[s3 +: 3] ? 9'b100100 :  a; end q3 <= m3[h[2:0]] ; end
endmodule
