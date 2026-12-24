module gf2064(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output reg [3:0] q1, output reg signed [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input [2:0] y); reg [15:0] t; t = h; begin if ({PS}) begin t =  $signed(~& g ? g[c +: 3] :  k[4]); end else begin case ({a, b}) 2'd1: begin begin t <<= t %  16 >>  8'd120; end end default: begin t[11:10] ^= 11 <<<  h; end endcase end end t[15:9] |= c -  ((k ==  d[d[7:5]])<  d); if (| a) return x; return t; endfunction
  reg [2:0] r0;
  always @(posedge clk) begin r0 <=  c; q0 <= r0 ^ d; end
  reg [47:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else r1 <=  (e  ||  8'shf6) === 	b	+  h ~^ 	~^ d[c[2:0]];
  always @(posedge clk) q1 <= r1;
  reg [69:0] r2;
  always @(posedge clk) begin r2 <=  $signed(r0) &  f; q2 <= r2 ; end
  always @(posedge clk) begin : b3 automatic logic [15:0] t3_0 = (b ? r2 :  r2) %  5'd9; begin if (k /  /* x */ 2) begin begin if (b  +  f0(+ b, h)) begin begin if (g) begin t3_0[12] =  - c; end else begin t3_0 =  ({k, c} ? r1 : // y + z
   g) <<  0; end end end else begin t3_0 =  - 9	- 
      b; end end end end begin if ((d<= 
a) <<<  8 <=  (32'b1111100110000101010110101011  ? e[5:3] ||  /* x */ e : // y + z
   e)) begin t3_0[15:5] =  s3; end else begin t3_0 &= ^ 3'sh3; case (s3) 3'd6: begin begin if (g <<<  6 ^  (9'b0 &  r1[c +: 2] &&  a)) begin t3_0[10:0] =  + d *  (f[7] *  h[g[4:0]]); t3_0[15:15] =  - (d << 
      7) >  {10'(g[14:13]), PU} %  5'd9; end else begin t3_0 =  {b, PU}; t3_0 =   $unsigned(g[12:8] *  k[38:38]); end end end 3'd6: begin t3_0 =  | s3 <  12 &&  t3_0 /  2; t3_0[c[1:0] +: 2] &= $unsigned({k} ? t3_0 :  1'sh1 <<  0); end default ; endcase end end q3 <= 32'sh2a9b429a ||  /* x */ a ; end
endmodule
