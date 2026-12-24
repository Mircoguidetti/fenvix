module gf2015_c0 #(parameter N = 3, parameter signed [5:0] K = 0) (input clk, input signed [8:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x - K; assign v = x % 5;
endmodule
module gf2015_c3 #(parameter N = 1, parameter signed [5:0] K = -4) (input clk, input [8:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf2015(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [15:0] q0, output [31:0] q1, output reg signed [7:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf2015_c0 u0 (.clk(clk), .x(b ~^  $signed({g, g, s3})), .y($signed(& b
/  5)), .v(v0), .z(z0));
  wire signed [7:0] w1 = $unsigned(9'd64 ~^  a) >>  f;
  assign q1 = 0 |  a;
  int r2 = 0;
  always @(posedge clk) begin case (d[7:5]) 7: begin casez ({a, b}) 2'b1?: begin begin if (33'sheb344ffe !=  // y + z
  e) begin r2[d[1:0] +: 3] <=
 ~& (b ^~  // y + z
  a ? w1[a +: 2] :  g); r2[d[1:0] +: 2] <=  ({4{c}} ? s3 :
 &	e[d[2:0] +: 4]) ||  14; end end end 2'd3: begin case (c) default ; 5'd24, 1: begin r2 <=  - f -  c%  4'sd5; r2 <=  c[c[1:0]] >  (g >=  s3); end 5'd0, 1: begin r2[17] <=  +(a *  c); end -2: begin r2[19:19] <=  ('h7180cefc -  w1[7:7]) %  3; end -2: begin r2 <=  e ===  e[6:6]; end endcase r2[c[1:0] +: 3] <=  k; end 2'b01: begin casez (c[1:0]) 1: begin r2 <=  e ~^  c <=  b; end 2'b00: begin r2 <=  20'(w1); end 2'b?0: begin r2 <= b >=  -	h[c +: 3]; end 3'd2, 3: begin r2 <=  (f[11:10] ? d :  b) >=  d +  s3 -   (k <<  2); end default: begin r2[c[1:0] +: 1] <=  c ? a &&  1 ||  $signed(w1[7:7]) :
 16'b1101000110001111; end endcase case (e[1:0] + 1) 2: begin r2[13] <=  f * 
      (b ? e	:  k); r2[d[1:0] +: 3] <=  ~| f <<  4; end 2: begin r2 <= /* x */  c[1:1] *  f[11:11] &&  f; end default: begin r2 <=  ~^ f *   d; r2 <=  $unsigned(c[1]); end endcase end 2'b0?: begin begin if (!
(signed'('1) ? e[d[2:0] +: 4] :  a >=  // y + z
  e[7:6])) begin r2 <=  {f, e} ^~  a == b; r2[1] <=  k[33:15]
      && e; end end begin if (e ^  (a ^~  f ||  g)) begin r2 <=  c; end else begin r2 <=   {PU} |  e && 
      ^ 5'd0; r2 <=  (b!=  k) +  a <  3'd1; end end end default ; endcase end 4'd12, 0: begin casex (d[7:5]) -3: begin begin if (b  ~^  (d[6:5] ? d :  c)) begin r2 <=  h ? {PU, s3} ==  'h4 :  {3{h[26:20]}}; r2 <=  a ? b :  4; end end case (d[7:5]) 6: begin r2[3] <=  a !=  w1 & d[5:5] >=  f[d[2:0] +: 1] &&  c; end 5: begin r2 <=  {PS, f, k}; end endcase end 3'b?01: begin begin if (f ||   d) begin r2 <=  h ? k :  (b // y + z
  ? a
      :  e[5:4]) % 	5; end else begin r2 <= // y + z
   f[d[2:0] +: 1]  ? f
:  d; end end end 4'd13, 0: begin begin if (e  *  e[a +: 4] <<<  8 /* x */ ? a -  1'b1 ||  e :  g[4:1] ^~ b) begin r2 <= f; r2[29:23] <=  (b ~^  k) /  4'sd5 >=   int'(e); end else begin r2 <=  g <  16'd17439 ~^   ('h3e ^~  d[7:7] &  d); r2 <=	 $unsigned(k[31:27]); end end begin if ({PS, d} ^~  g) begin r2[27:23] <=  k; r2 <=  ^ w1; end else begin r2 <=  c&&  h ? {3{d}} : // y + z
   f; end end end default: begin begin if (33'sh17e885a01 == 
      f) begin r2 <=  d <<<  ({k, a, PS} >>  3); end else begin r2 <= g ? h[31:30] :  9'(32'd2605268911) ^~  a; end end r2[21:18] <=  ~& (! (~^ w1)); end endcase begin r2[31:31] <=  {d, h}; end end 3'd2: begin r2 <=  (c != 3'b110) /* x */ >>>  6; end endcase q2 <= r2 + 1; end
  wire [3:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf2015_c3 #(.N(6), .K(-5)) u3 (.clk(clk), .x(~^ a), .y(h), .v(v3), .z(z3));
endmodule
