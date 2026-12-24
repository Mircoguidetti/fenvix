module gf1141(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [7:0] q1, output reg signed [31:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [7:0] x, input [2:0] y); reg [15:0] t; t = 9'(f[10:9]); begin t >>>= c[2:1] >>>  7 <=  b; end t[11:7] <<<= 4'd12	+  (f ||  // y + z
  k[27:27]); t =  $unsigned(f[12:11]); f0 = a
      ^  s3; endfunction
  reg [6:0] r0;
  always @(posedge clk) begin begin if (| // y + z
  f) begin r0 <=  ^
      (PN &  (s3[1:0] |  g)); end end q0 <= r0 + 1; end
  integer r1;
  always @(posedge clk) begin begin begin if ((d <  a &  6) << 
8) begin begin if (c
      -  (a ==  h[16] ? k :  b)) begin r1 <=
 (r0 ^  k[33:18]) *  (3'sh6 *  'h0) ===  (r0 ? k // y + z
  !=  e[6:5] :  r0 >>  2); end else begin r1[29:26] <=  (d[7:4] ? g[d[3:0]] :  2'sh2 ^~  e[7:7]) != 
d >=   b; r1 <=  b ^  (PS
      ^  ^ f); end end end else begin r1[15] <=  33'd8368897222 %  8; end end casex (e[1:0] + 1) 4: begin begin r1 <=  f0($unsigned(s3), f) ==  k; r1 <=  + f; end r1 <=  (5'b10100 ? f0(4'd6, f[c +: 2]) :  r0) ^  ((k /* x */ ? e : c) ~^  g[3] >>  k); end 4: begin begin r1 <=  10; r1 <=  s3 ===  r0; r1 <=   (4'b1110 ==  e) <<  {d, PS} <  (k[29] <  k <=  f); end r1 <=  r0[6:6] >=  4; end default: begin begin if ((a <<  3) /  1 <<  d[5:5]) begin r1 <=  'h4 *  f[7]; end else begin r1 <=  $unsigned(f)? ! (a *  e[7:6]) :  k; end end casex (e[1:0] + 1) 1: begin r1 <=  & g; end 3: begin r1 <=  $unsigned(a) |  s3 ? a +  e <<<   7 :  e; end 2: begin r1[5] <=  {11'(a), 12'(b)} // y + z
  ^  4'b110; end 4: begin r1 <=  int'((3 ===  g)
      >  d); r1[30:9] <=  ~& (b >>  7) ||  byte'(d[2:2]); end endcase end endcase end q1 <= r1 ; end
  always @(negedge clk) q2 <= |  {4{a}};
  bit signed [9:0] w3; always @(*) begin w3 = s3[2:2] /  16; w3 =  w3; end
  always @(posedge clk) q3 <= w3;
endmodule
