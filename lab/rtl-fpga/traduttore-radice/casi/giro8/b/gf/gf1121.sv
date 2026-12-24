module gf1121_c0 #(parameter N = 3, parameter signed [5:0] K = 15) (input clk, input signed [32:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = K + y;
endmodule
module gf1121(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [15:0] q0, output reg signed [31:0] q1, output reg [63:0] q2, output signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [10:0] x, input signed [2:0] y); reg [4:0] t; t = unsigned'(^ a) %  1; begin if ({PU, 6'(32'd1385158193 <  b)}) begin begin if (+ $unsigned(d !=  s3[1])) begin begin if (x === 
      (t ^~ 
      x)) begin t >>>= e ? c :  -
b; t *= $signed((y <  8'shb7) <<<  2); end else begin t -= | (x >=  b +  y); end end t =  t; end else begin case (c) 5'd15, 2: begin t >>>= ~  s3; end 7: begin t =  h ? k :  f >=  f /* x */ ===  a; end default: begin t =  t ? 32'd159419562 /* x */ >>  5 ? y :  {3{d}} :  a; end endcase begin t =   (t ^~  16'd51334) *  (g*  (t ===  16'd35154)); t >>>= d; end end end begin if (unsigned'(k) <<<  /* x */ 6 &&  ~| (g ? k[s3 +: 1]	:  s3)) begin t |= ~^ 8 |  ~| k; t |= c; end else begin t[4:3] -= (x ^~  c !=  1'd0) +  c; end end end else begin t = {9'(b), a}; begin if (h[23:22] ? h -  /* x */ $signed(h) :  a >=  (k ^~  k[18:5])) begin casex (e[1:0] + 1) default: begin t =
       20'(x) >  b; end 2: begin t[2:2] <<<= ^ y *  /* x */ t; t =  b <<< $unsigned(e); end 1: begin t =  d <<  6 <=  (h ===  k >  6); t -= s3 ? 11
:  ~ b	>=  (f <  f); end 3: begin t =  f/  7; end 2: begin t[1] =  ~ f &&  e; end endcase end end end end if (PN >>  5) return s3; return t; endfunction
  function automatic signed [7:0] f1(input [10:0] x, input signed [7:0] y); reg signed [15:0] t; t = $unsigned(y[7:6]); t[15:15] = // y + z
   ! 16 +  t; t >>= ^ 4'b1101 ^  x[d[2:0] +: 1] *  b; t ^= 3'd5; if ($unsigned(f) ===   f // y + z
  !=  $unsigned(b)) return ($unsigned('h5) ? f :  2'sh3) ? $signed(e[d[2:0] +: 3] /  3) /* x */ :  s3 -  b >>   (d[7:2] ===  f[11:5]); return t; endfunction
  wire [7:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf1121_c0 #(.N(2), .K(-8)) u0 (clk, + // y + z
  ($signed(k) // y + z
  +  (PU ===  d)), 1'sh0 !=  (a
      ? h:  c), z0, v0);
  logic signed [31:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PS; else r1 <=  k[39] ^  k[c +: 4] *  h;
  always @(posedge clk) q1 <= r1;
  always @(negedge clk) q2 <= | 14 >>   d[2:1];
  wire signed [7:0] w3 = k;
  assign q3 = {f};
endmodule
