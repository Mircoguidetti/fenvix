module gf114(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg [0:0] q1, output reg signed [63:0] q2, output reg [31:0] q3, output reg signed [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [6:0] r0;
  always @(posedge clk) begin begin if (({k, 4'(d), g} ||  e[5] /  1) /  8) begin begin if ($signed(c[1:0])) begin casex (c[1:0]) 2'b00: begin r0 <=  ({PS, e, k} ? f ~^  b  :  b) <  (h !=  c); r0[5:5] <=  d ~^ (e[6]&&  2) *  // y + z
  (c
||  10); end 2'b?0: begin r0 <=  & (d[2:0]
/  5) /  4'sd5; r0 <=  20'(b) <<<  h	>  a; end 2'b1x: begin r0 <=  (e ^~  /* x */ e[5:4]) >=  (f ~^  g); r0 <=  e[6:5] <=  ~| // y + z
  (e ? 16'b1001001000111001 :  h[a +: 2]); end default ; endcase begin if (c ||  f) begin r0 <=  a; r0 <=  (a ? {g, g[2]} :  k<<  32'd1508320305) ? h :  c; end else begin r0[6:5] <=  (g - s3) *  {3{g}}; end end end end end end q0 <= r0 ^ d; end
  shortint r1;
  always @(posedge clk) begin casex (e[1:0] + 1) 1: begin r1 <= | (~ (k ===  g)); end endcase q1 <= r1 ; end
  always @(negedge clk) q2 <= e ===  d[d[7:5]]&  b &&  s3;
  reg [3:0] w3; always @(*) begin w3 = r0 ? d
<<  9 ~^  c <<  s3 // y + z
  :  s3; w3 =  (r1[d[3:0]] &&  a) <  d[c +: 1] &&  f; end
  always @(posedge clk) q3 <= w3;
  reg [15:0] m4 [0:7]; always @(posedge clk) begin m4[s3][7:0] <= 4'sh8 ===  d; q4 <= m4[c[2:0]] >>> 1; end
endmodule
