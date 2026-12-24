module gf1102_c2 #(parameter N = 5, parameter signed [5:0] K = -20) (input clk, input [8:0] x, input signed [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = x % 5;
endmodule
module gf1102(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [32:0] q1, output [27:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  shortint r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 31; else r0 <=  | /* x */ $unsigned(b);
  always @(posedge clk) q0 <= r0;
  logic signed [69:0] w1; always @* begin w1 = 33'sh10fb099e8 |  e  &&  2'd3 ? d	>=  (r0[d[3:0]] >=  k) : b; begin w1[34:25] <<<= (d &&  !
      h) /  4'sd5; begin if (f |  b) begin begin if ((b // y + z
  !=  // y + z
  (k[27:27] ||  b))	<  (c[1:1] |  b)) begin w1[65:62] =   d <  (9 ^  s3[1:0]); end end end else begin casex (c) 4'bx0x0: begin w1[c[1:0] +: 1] =  (a=== 
      ^ b) >>  (s3[2:2] <<  4) +  r0; end 4'b?1?x: begin w1 |= $unsigned(w1); w1 >>>= (a  >>   s3 >>  2) /  4'sd5; end default: begin w1 = /* x */  t5'(d[c +: 3]) // y + z
  !=  $signed(c); end endcase begin w1[56] =  (r0 ^  k) <<  4; w1 =  9'(g[14:6]); w1 =  ! h; end end end w1[65:43] =  k /  3 ? k :  s3; end end
  always @(posedge clk) q1 <= w1;
  wire [7:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf1102_c2 u2 (clk, 3'd0  ? 'hf :  4'b10, e ==  (^ s3 === 
g[9]), z2, v2);
  reg [31:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[c[2:0]][15:0] <= 20'(f) !=  a; if (b) m3[c[2:0]][31:16] <= s3 %  3'sd2 & 	g[10:10] +  2'd2 >=  (r0 ^~  a); end q3 <= m3[c[2:0]] * d; end
endmodule
