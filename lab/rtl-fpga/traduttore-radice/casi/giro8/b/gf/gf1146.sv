module gf1146_c3 #(parameter N = 7, parameter signed [5:0] K = -6) (input clk, input signed [8:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = K + y;
endmodule
module gf1146(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [63:0] q1, output reg signed [7:0] q2, output [35:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input [2:0] y); reg [8:0] t; t = s3 *  h %  16; begin if (x %  2  <<  e ^~  // y + z
  {e, 12'(y[1:0])}) begin begin if (b <  $signed(16'shaecc) // y + z
  !=  (t	? 8 :  g) >  (e[s3] &  k)) begin t =  ((f ? e :  16'b1101000111110111) !=  x[7:7]) <<< 
      c %  // y + z
  1 // y + z
  /  4'sd5; case (e[1:0] + 1) 2: begin t *= k; t[c[1:0] +: 1] >>= a >>> 
      2; end 0: begin t[8] =  t[7] ? ! a :  - (f &  d); t[8] =  k; end default: begin t[5:2] -= signed'(g); end endcase end else begin case (e[1:0] + 1) 4: begin t[2] =  - s3; t =  x[7:7]; end 1: begin t =
       d	>=  (s3~^ 	a !=  /* x */ g); t =  - h[30:27] ? x ==  (a !=  a) :  ! $signed(b); end default: begin t =  d |  t <=  /* x */ 'h4 ==  h; end endcase end end begin begin t =  t <<<  (a +  d ^ 
      PS); t[4] -= t5'(d) && 	s3; t =  $unsigned(a); end t -= {PS, d, PU}; end end end t >>>= (y[2:2] *  d |  t) >  y; f0 = | ({8'(d[0])} -  'h3d); endfunction
  int w0; always @(*) begin w0 = k /  3'sd2 ~^  e +  (a +  g); w0[2] = /* x */  b; end
  always @(posedge clk) q0 <= w0;
  reg [0:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 5; else begin if ($signed(w0 +  'hb2)) begin r1 <=  {c[3:3]}; case (e[1:0] + 1) 4: begin begin if ($signed(h)) begin r1 <=  $unsigned(b) ? f[10:3] :  a %  5 <<  4; r1 <=  20'(k) +  (b >>  5); end else begin r1 <=  ~^ (d &&  f) !=  e; r1 <=  ((d[6:6] ~^  g) == 
      b) >  a; end end r1 <=  8'b1100000 ==  ! d; end 2: begin r1 <=  w0[25:14] ^~  f0(a, h); r1 <=  ~& ((5 ? h :  9'sh102) >=  ^ w0); end default: begin begin if (g >>  (a
      ? b :	 h) +  'h7) begin r1 <=  f[12:9]; end end end endcase end else begin begin if (s3[1]) begin begin if (& {PU, b, PU}) begin r1 <=  ! w0 ^~  {4'(f[11:7]), c}; end else begin r1 <=  w0 >>  c ||  $signed({PS}); end end r1 <=  k ^  8'd99 >=  h; end end end end
  always @(posedge clk) q1 <= r1;
  reg [31:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[s3][15:0] <= k[28:19]	<<  5; if (b) m2[s3][31:16] <= ^ 33'b10011000000001001010011110111111	<<<  (f /* x */ ~^  (11 ^~  5'd18)); end q2 <= m2[h[2:0]] >>> 1; end
  wire [15:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf1146_c3 #(.N(6), .K(-6)) u3 (.clk(clk), .x(1'd1 /  3), .y(d), .v(v3), .z(z3));
endmodule
