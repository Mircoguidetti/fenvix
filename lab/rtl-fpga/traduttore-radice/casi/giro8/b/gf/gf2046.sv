module gf2046_c3 #(parameter N = 4, parameter signed [5:0] K = -6) (input clk, input [32:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = ~y;
endmodule
module gf2046(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [7:0] q1, output reg signed [7:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [30:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 1; else r0 <=  d *  (b <<  (g ^  e));
  always @(posedge clk) q0 <= r0;
  byte unsigned r1;
  always @(posedge clk) begin case (c) -2: begin case (s3) 4'd9, 1: begin begin if (signed'(g)) begin r1[7] <=  16'sh5aeb; end end r1[3] <=  g >  {s3}; end 3: begin r1 <=  $unsigned(g); end default ; endcase r1 <=  k[2] !=  r0; end 2: begin begin if (unsigned'(f >>  'hdd <<  1)) begin begin if (13 >  (s3[1:1] ||  c <<<  6)) begin r1 <= /* x */  {c[c[1:0]], 4'(s3)} <  d; end else begin r1 <=  (a ==  (g[15:11] ^~  a)) >  (e
      <  (c[1:1] ||  a)); end end r1[6] <=
 f
^  f; end else begin r1 <=  e; end end case (s3) -2: begin r1 <=  (g&  b) - 
      s3[2:2] ||  k *  (k /  16); r1 <=  (c >  19 ^~  k >=  14) >>  4; end 4'd12, 1: begin begin if (b) begin r1 <=  h; r1 <=  s3[0:0]; end else begin r1[7:7] <=  19
      ===  a; r1[d[1:0] +: 1] <= r0[s3 +: 2] &  5; end end end 3'd4: begin begin if (r0[s3 +: 2]) begin r1[4] <= // y + z
   e[s3]; end else begin r1[5:3] <= int'(a); r1 <=  d; end end casex (e[1:0] + 1) 1: begin r1 <=  a >>>  a; end 1: begin r1[7] <=  $signed(s3 <  r0 &  // y + z
  h); end 1: begin r1[0] <=  {c, 11'(e)}; end endcase end 3'd5: begin r1 <=  h[g[4:0]] -  f[12:12]; end default ; endcase end default: begin r1[7:3] <=  $signed($unsigned(g)); end endcase q1 <= r1 ^ d; end
  reg [15:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[c[2:0]][7:0] <= e // y + z
  %  7; if (b) m2[c[2:0]][15:8] <= h[d[4:0]] %  5 ==  (1 ~^  e); end q2 <= m2[h[2:0]] * d; end
  wire [15:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf2046_c3 u3 (clk, k, r0, z3, v3);
endmodule
