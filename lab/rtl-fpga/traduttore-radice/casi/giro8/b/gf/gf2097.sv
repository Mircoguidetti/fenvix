module gf2097_c3 #(parameter N = 8, parameter signed [5:0] K = -6) (input clk, input [3:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x + y; assign v = x % 5;
endmodule
module gf2097(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg signed [31:0] q1, output reg [0:0] q2, output [35:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [0:0] r0;
  always @(posedge clk) begin begin if (+ a <  d[6:4]) begin r0 <=	 f ^  3; end else begin r0 <=  8; r0 <=  ~ (g <<<  0) &&  2'b0 <<  3 >=  6 *  b; end end q0 <= r0 + 1; end
  logic [32:0] w1; always @(*) begin w1 = c *  d[3:3]; begin if (20'(f <  b ==  h[0])) begin w1[12:9] =  f ||  e |  a; case (c[1:0]) default: begin begin w1[c[1:0] +: 3] =  e <=  r0; end end 5: begin casez (c) 4'd2: begin w1[30:29] =
       $unsigned(a ? a : // y + z
   32'd2607852936) // y + z
  ^  ~^(d ? g :  r0); w1 <<<= g[0] %  5'd9 ===  a ? e :  h[c +: 2] ~^  s3 >=  b; end 5'd29, 0: begin w1[17:5] =  f; w1 += {c, PS}^~  w1[d[2:0] +: 4]; end 4'b0010: begin w1 =  d ===  (d ? d[4:1] :  r0) %  16; end endcase w1[23:19] >>= e +  (g[12:1] ==  r0) >>  9; end 3'd4, 2: begin w1 =  8'd108; begin w1 =  k[s3 +: 4]; w1 = /* x */  d; w1 =  a; end end 4: begin casex (c[1:0]) 2'b00: begin w1 =  s3 <  (d ==  w1); w1 =  PN %  16 >>>  (s3[0]
      <  a ===  h); end 2'bx?: begin w1 += $unsigned(a); end 2'b11: begin w1[27] =  PN -  ^ g ^  9'sh137; end default: begin w1 += s3 <=  g[a +: 2]; w1 =  b; end endcase end endcase end else begin case ({a, b}) -2: begin casex (c) 4'b00??: begin w1 *= (e ? b : w1[d[2:0] +: 3] ? e :  k[24]) -  (k ? b ~^  w1 :  g <<  a); end 5'd30, 2: begin w1 =   (c >  e) +  $signed(h /  8); end 4'b?1?0: begin w1 *= s3 <=  ~ g; w1 =  {h[29:12]}; end 4'b?000: begin w1 =  ~^ (+ 16'sh5000 *  (k ^~  /* x */ 1)); end default: begin w1[27] =  e[4:1]; end endcase end 7: begin w1[32:31] =  (32'd2008704279 +  9'b111011001 ===  f) +  b; end 7: begin begin if (b) begin w1[32:32] =  - (9!= $signed(r0)); w1[26:26] += 10 <<  /* x */ 3; end else begin w1 =  c ==  w1[16] ? t5'(s3 >  h) :  c <<  1 ||  (r0 ||  f); end end casex (d[7:5])  3'bx?x: begin w1 ^= e[7] / 7; end -1: begin w1 =
 w1 ? w1[31:8] :  $unsigned(h[30:20])
      ? 4'd7 :  ~^ w1; w1[9] ^= c; end 3'b11x: begin w1[18:3] =  | (h[29:25] *  1 +  d); end endcase end default: begin begin w1 =  b; w1 =  (g &&  d) %  3; end end endcase w1 += s3; end end end
  always @(posedge clk) q1 <= w1;
  always @(negedge clk) q2 <= 'h3dd8ecd1;
  wire [15:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf2097_c3 #(26) u3 (.clk(clk), .x(w1 <<  1 ~^  (8'sh2f-  PU ||  20'(k))), .y((k  ? f[11:11] : a) ==  h !=  /* x */ a), .v(v3), .z(z3));
endmodule
