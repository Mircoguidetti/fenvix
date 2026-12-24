module gf2043_c2 #(parameter N = 5, parameter signed [5:0] K = -9) (input clk, input [3:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = ~y;
endmodule
module gf2043(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [31:0] q1, output [6:0] q2, output [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [4:0] t; t = ~^ (s3 <=  | s3); t &= 7 ^~  b !=   f; if (PU %  8) return f[8:1] <=  t; return t; endfunction
  bit [5:0] r0;
  always @(posedge clk) begin r0[2] <=  (33'b100100010010101101010111011001010 ===  b) >>  7 >>>  h; q0 <= r0 ; end
  bit signed [9:0] r1;
  always @(posedge clk) begin begin if (c >  3'd0 +  $unsigned(3'sh1)) begin begin if ({3{5'(g >>>  /* x */ k)}}) begin begin if (e +  (g ^  g[10]) +  (f
? b	*  9 :  g[d[3:0]])) begin r1 <=  ^ c[3] >>  5; r1 <=  f0(b, 20'(4)); end else begin r1 <=  ~& d[6:6]; r1 <= /* x */  (r0 ? b : // y + z
   b) *  a &&  // y + z
  | c; end end end else begin begin r1[3] <=  d; r1 <=  (g >  b ? '0 :  {PU, g[0]}) ? byte'(d) ? 3'd3
      <<<  1 :
       s3[1] :  1'b1 ~^  (e || k); r1 <=  - /* x */ f; end r1 <=  d +  e[s3 +: 3] ^  e; end end casex ({a, b})  1: begin r1[d[1:0] +: 2] <=  ~ (b ~^  (c ||  e)); begin if ((12 ? f :  d[7:6]) /  4 ===  // y + z
  (g[c] >=  k ? ! d[3:2] :  3)) begin r1 <=	 s3; end end end endcase end else begin r1 <=  h; begin if (1'd1 ~^  ^ s3[2]	>> 
{g}) begin begin if ((12 ===  g) *  f[12]) begin r1 <=  ~ d; end else begin r1 <=  g; end end begin r1 <=  ~ (b ? 1'b0 :  r0) <<<  b; end end else begin begin r1[d[1:0] +: 3] <=  h[8] ^~  // y + z
  {4'(h
      <<  1), PU, f}; r1[8] <=  PN === 
      {3'(h), PU, h[g[4:0]]} %  3; r1 <=  $signed(3); end end end end end q1 <= r1 ^ d; end
  wire [3:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf2043_c2 u2 (clk, b ~^  8 / 
4, h *  (r1 <<<  2), z2, v2);
  wire signed [2:0] w3 = r1[9:6]
      >=  g[d[2:0] +: 1] <=  k[34:33] // y + z
  ^~  h ===  r0[4:1];
  assign q3 = h %  4'sd5;
endmodule
