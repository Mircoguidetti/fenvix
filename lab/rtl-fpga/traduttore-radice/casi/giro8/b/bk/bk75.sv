module bk75(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0_0, output reg [0:0] q0_1, output reg [3:0] c0, output reg [7:0] q1_0, output reg [12:0] q1_1, output reg [11:0] c1);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [31:0] x0_0;
  function [7:0] fv0(input [7:0] z); fv0 = z + x0_0; endfunction
  always @(posedge clk) begin x0_0 <<<= s3 >>>  2; begin if ({g, d[6:5], g}) begin x0_0[d[1:0] +: 2] |= ~| byte'(x0_0); begin if (b %  4'sd5) begin x0_0 >>= e[7:5] |  h[s3 +: 1]; case (e[1:0] + 1) 1: begin x0_0 =  ^ (& (s3 %  5'd9)); x0_0[24:24] =  b |  k; end 1: begin x0_0 =  (x0_0[11:11] ? b :  s3) <  x0_0; x0_0 =  ! (~^ (b ===  a)); end endcase end end end else begin x0_0 >>>= f <<  9; end end x0_0 += ~^ (& (b |  g)); q0_1 <= fv0(h); q0_0 <= a; end
  logic signed [3:0] w0; reg [69:0] wt0; always_comb begin wt0 = k &  b; w0 = '1 +  s3; w0[3] =  wt0[9]; w0 >>= $unsigned(h[25]) *  b; end
  always @(posedge clk) c0 <= w0;
  reg [7:0] x1_0;
  logic [3:0] x1_1;
  reg signed [31:0] x1_2;
  always @(negedge clk) begin begin if (a -  (d[2:2] ===  g[13:8]) &&  (x1_0[5] <<  7) /  4) begin x1_0[6] =  {1{a}} ? (wt0 &&  d) ^  {s3, x1_1[0]} :  e; end else begin begin if (! f ~^  9'd88) begin x1_2 -= w0 !=  (s3 ^~  (f[10] ? c :  x1_0)); end else begin begin if (~| a <  ~| x1_0) begin x1_1 =  (b ? PN :  k[30:13]) %  4'sd5; end end end end x1_2 =  0 <=  (s3 !=  x1_2) <=  x1_2; end end q1_0 <= $unsigned(c[3:3] -  f[12:12]) ||  b; x1_2 =  4'd7 <=  {PU, 3'(d ? a :  9'b11001), b}; q1_1 <= x1_2; end
  logic [11:0] w1; shortint wt1; always_comb begin wt1 = & (2'd3 <<<  a); w1 = $signed(^ k[38:23]) ? f ^~  a :  f ===  e; w1[d[1:0] +: 2] <<= f ===  {PU, PS, PS}; case (d[7:5]) -1: begin w1 <<<= (h ^  wt0 /  2) -  (w1 >>  (s3 |  g)); wt1[3] |= {a}; end default ; endcase end
  always @(posedge clk) c1 <= w1;
endmodule
