module gf1031_c2 #(parameter N = 7, parameter signed [5:0] K = -20) (input clk, input signed [8:0] x, input [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = ~y;
endmodule
module gf1031_c3 #(parameter N = 9, parameter signed [5:0] K = -11) (input clk, input signed [8:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = x % 5;
endmodule
module gf1031(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg signed [12:0] q1, output [35:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [3:0] x, input signed [2:0] y); reg signed [15:0] t; t = (b <=  c) <<<  7 << 
$unsigned(d); t[4] *= e[7] /  3
? s3 <=  s3 &  b :  + t[6]; if (x[c[1:0]] <<<  4) return 20'((b ==  d) <=  33'sh16ea9b908); return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [2:0] t0_0 = ({1'(16'd45962), e, h} ? d :  {b}) == 
      k; t0_0[2] =
       {9'(k[d[2:0] +: 4]), h}; casez (s3) 7: begin t0_0 =  d << (k[s3 +: 4] << 2); end 3'b??1: begin casex (e[1:0] + 1) default: begin t0_0[1] =   ~& b; t0_0[2:1] =	 ^ d; end 4: begin casex ({a, b}) 0: begin t0_0 =  f >>  ({PS} >  (g !=  b)); t0_0[2:2] += c !=  19  %  16 +  b; end 3'd2, 1: begin t0_0 ^= 14 -  b >  ({f, 11'(e[2:2])}
> 
h); end default: begin t0_0 =  g; end endcase t0_0 =  $unsigned(c[2:1] >=  16'd2437); end 2: begin begin if ({8'(t5'(d)), a} <  (e <  d[d[7:5]] >  c)) begin t0_0 *= (c[c[1:0]] |  t0_0) +  (15 +  d[a +: 4]) ? s3 :  f[10:10]; end else begin t0_0 = // y + z
   (h ||  c) /  4'sd5; end end case (d[7:5]) -3: begin t0_0[2:0] =  a >>   9; end default: begin t0_0 =  b &  + b <=  t0_0; t0_0 =  f ? int'(3'sh5) :  e; end endcase end endcase case (d[7:5])  3'd7: begin begin t0_0 =  e -  (c |  h) ||  e ===   | b; end end 3'd1: begin t0_0[2:1] *= $unsigned(e) ? t0_0 /* x */ :  PS %  8  ^  3; end endcase end default ; endcase begin if ({3'(a), t0_0[2]} // y + z
  -  (s3 -  (g /* x */ ||  7))) begin begin if (e ||  f) begin t0_0 =  k >  t0_0 ===   9 ? f0(~	a, - t0_0) :  h; t0_0[2] =  ~& (b <=  k); end else begin begin if ({5'({f, e})}) begin t0_0 =  a >>> 
      6; t0_0 &= 16'd40631 /  4'sd5; end end end end case (e[1:0] + 1) default ; 0: begin t0_0[2:2] =  $signed(c) <<  3; end endcase end end q0 <= e <<<  3 >> 6 ; end
  reg signed [31:0] r1;
  always @(posedge clk) begin r1 <=  ! (9'b1100111 ===  f[8:6]) ? (f[3:1] | e) &  15 :  g <<<  2 >  (b ^ g); q1 <= r1 + 1; end
  wire [15:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf1031_c2 #(18) u2 (clk, $signed(k ~^  b) ==  (d ? 3 :  2) /  3'sd2, {h[30:28]}, z2, v2);
  wire [3:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf1031_c3 #(.K(2)) u3 (clk, $unsigned(c) >=  (PU <  PS), k, z3, v3);
endmodule
