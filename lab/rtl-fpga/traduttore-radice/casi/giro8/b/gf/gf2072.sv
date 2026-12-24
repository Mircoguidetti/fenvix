module gf2072_c1 #(parameter N = 5, parameter signed [5:0] K = -5) (input clk, input signed [32:0] x, input [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf2072_c2 #(parameter N = 8, parameter signed [5:0] K = 6) (input clk, input signed [8:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = K + y;
endmodule
module gf2072(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output [6:0] q1, output [35:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [10:0] x, input signed [2:0] y); reg signed [4:0] t; t = {3{PU}}; t >>= (a <<  t) +  (e >  /* x */ s3 &&  x); if (y) return s3 *  {f, h[6]}; return t; endfunction
  function automatic [7:0] f1(input signed [7:0] x, input [2:0] y); reg signed [8:0] t; t = f ~^  + h; begin if ({1{PS}}) begin t[2] =  d <<  4  ~^  c[1:0]; end end if (& h) return b ===  c; return t; endfunction
  logic signed [15:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PU; else casex (c[1:0]) 2'b?1: begin case ({a, b}) 3'd4, 2: begin begin if ($unsigned(s3)) begin r0 <=  9'(a ===  // y + z
  (a ^  c)); end else begin r0[5:5] <=  4'sh2 >=  (- k[34] ? d :  s3 ||  b); r0 <=  c[3:2] != 
s3; end end end 0: begin r0[13:0] <=	 d[d[7:5]] ||  f ===  b <  d; end default: begin case (c) default: begin r0 <=   e; end 3: begin r0[15:12] <=   f; r0 <=  + {PS, e}; end 4'd3: begin r0[15] <=  e <<  2 <  e <<  9; end 5: begin r0[15:1] <=	 !	(d[7:7]  >>  4 <  h); end endcase end endcase end 2'b1x: begin r0 <=  33'sh81338a0; end 2'b00: begin r0[12:2] <=  a
      >>  7; begin if (b ? b ? c :  s3 :  {e}) begin case (s3) 1: begin r0 <=  f1((a & 	b) %  3'sd2, (3'b0
      & 
      a) %  1); r0[14:14] <=  (- k ? b >>  3 :  d) <=  h; end 4: begin r0 <=  e ^~  // y + z
  b; end -3: begin r0 <= /* x */  d  <=  (a ? a :  f) ? int'(e) :  10; r0[12:2] <=  k ||  c
      >= a; end default: begin r0[1:0] <=  (k /* x */ ? c :  c[3:0] ^~  10) -  (0 ||  d); end endcase r0 <=  a  +  b ~^  a; end else begin r0 <=  | (20 ===  'hb1); r0 <=  f1(k[34:20], d) <<   (h	===  h)
!=  k[a +: 1]; end end end endcase
  always @(posedge clk) q0 <= r0;
  wire [3:0] z1; wire [2:0] v1; assign q1 = {z1, v1};
  gf2072_c1 u1 (.clk(clk), .x($unsigned({8'(k[s3 +: 4]), PU, r0})), .y(f0(~| {k[38:28]}, 9'd39 /  1)), .v(v1), .z(z1));
  wire [15:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf2072_c2 #(.K(20)) u2 (clk, ~| r0, f, z2, v2);
  logic [15:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 57; else begin if (f >  ! c ^  (a
      ^ 	g)) begin begin if (s3) begin begin if (int'({PU, PS, a})) begin r3 <=  ^ r0[a +: 4] <<<  4; end else begin r3[c[1:0] +: 2] <=  r0; r3 <=	 h[29:27]; end end r3 <= $signed(t5'(e)); end else begin r3[d[1:0] +: 3] <=  !
c; begin if ((c ^ 
      10) <= 
      $unsigned(f) <  (b ==  a)) begin r3 <= /* x */  ^ /* x */ (d ^~  16) >=  r0; end end end end casex ({a, b}) 2'b0?: begin r3[9:5] <=  ! (c[1:0] <<<  8) /  3'sd2; end default ; endcase end end
  always @(posedge clk) q3 <= r3;
endmodule
