module gf1005(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [12:0] q1, output reg signed [12:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input [7:0] y); reg signed [4:0] t; t = c[2:1] |  $signed(h[c +: 2]) &&  '0; begin if ((g[c] ? d :  16'b1101011100011101) >  (y[7:7] ^~  y) <=  (('h180a0d94 // y + z
  ||  1'd0) // y + z
  <  16)) begin t[4:4] >>= ! h; t[4:4] |= b !=  c[3:3]; end else begin t =  $signed(b); end end begin if (d[5:2]
      +  e) begin begin if ({b, 4'(s3)} *  a &  ~& h/  3) begin t[1:1] &= $signed(e !=  a)
>  a; end else begin t =
 s3 |  16'd47658; t =  d; end end end else begin begin if (({e, y, 4'(b)} ? g[2] :
       7) >>>  4) begin t += t; end end t[4:4] =  c ? $signed(e[7:5] ^~  8'd202) :  !	t; end end if (k !=  (y /* x */ &&  6) |  b) return f -  y == 
      s3[2:1]; return t; endfunction
  logic [7:0] r0 = 1;
  always @(posedge clk) begin casex (e[1:0] + 1) 3: begin begin begin if (a >=  c >>> 7) begin r0 <=  ~^ ((f <<<  8) /  // y + z
  8); end end end end 3: begin r0[c[1:0] +: 4] <=  h >>  /* x */ 2; end default: begin begin r0[d[1:0] +: 2] <=  e[6:6] ~^  (e[7:3]	| 
k[22:21]); end end endcase q0 <= r0 ; end
  int r1 = 1;
  always @(posedge clk) begin begin begin begin if (b
<=  (b /* x */ ^~ 	a >>  d)) begin r1[28:24] <=  c[1:1]
      >=  (2'sh0 ==  b) *  a; r1 <=  (e[3] ? g[11] :  g[c]) !=  f; end else begin r1[15] <=  h; end end r1 <=  & k; begin if (c ~^  b !=  f[2:2]) begin r1[17:8] <=  (~ h |  {PS, 1'(g), 8'(b)}) /  5; r1 <=  unsigned'(b); end else begin r1[4] <=  k[c +: 2]; end end end r1 <=  h; begin if ((g ==  g ? r0 :  1'b0) <  /* x */ r0) begin r1 <=  r0 <=  ('h3 ==  (4 ||  s3)); case ({a, b}) -2: begin r1 <=  e ||  13 ||  s3; end 4: begin r1[26:15] <=  byte'($unsigned(b)); r1 <=  c[3] >>  // y + z
  9; end default ; endcase end else begin r1 <=  d <<<  7; end end end q1 <= r1 + 1; end
  always @(negedge clk) q2 <= e[7:7] &&  e &  a ===  k[21:1];
  always @(posedge clk) begin : b3 automatic logic signed [32:0] t3_0 = b <<<   4; automatic logic [47:0] t3_1 = a; automatic logic signed [30:0] t3_2 = {2{s3[2]}}; begin if (d /  4'sd5) begin begin if (g[d[2:0] +: 4] <<  4) begin t3_0 =  r1[31:30] <=  a; end end t3_1 =  s3; end end t3_0[25:19] =  byte'(t3_2); q3 <= ! h ; end
endmodule
