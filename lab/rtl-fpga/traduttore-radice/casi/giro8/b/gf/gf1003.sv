module gf1003_c0 #(parameter N = 2, parameter signed [5:0] K = -2) (input clk, input signed [3:0] x, input [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y - x;
endmodule
module gf1003(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [6:0] q0, output reg [12:0] q1, output reg signed [3:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [3:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf1003_c0 #(0) u0 (.clk(clk), .x((e ==  {1{PU}}) <  (d <  d[5:3]<=  h)), .y(~| (~ b)), .v(v0), .z(z0));
  logic signed [3:0] w1; always @* begin w1 = b; begin w1 =  9'(b) &  (w1[3:1] ~^ 
k[c +: 3]); w1 =  f -  g
||  w1 <<  9; w1 =  + (s3[1:1] <<<  (PU? a :  a)); end begin if ($signed(f)) begin begin casez (s3) 3'b???: begin w1 += ((g[s3 +: 1] /* x */ ? a :  w1) ===  (b ||  16'd61781)) *  e; w1 =  t5'(a <  $signed(e[3:2])); end default: begin w1 |= + (& g) !=  (w1 !=  b >  b); w1[3:2] >>>= {PS}; end endcase begin w1 <<<= $unsigned($signed(k)) <<<  // y + z
  8; w1 >>>= {g}; end begin if ('1  ^~   (d[7:4] ? s3 :  k[23]) &&  33'b100101000111011100110110001100011) begin w1 =  ((a ? g :  w1) |  8'd30 <<<  3) <<<  8; w1[2:1] |= -
      (b	>>  2); end else begin w1 |= {3{PU}}; end end end begin if (b |  b <=  s3 >>>  s3) begin begin w1[1:0] = // y + z
   (c >>>  c <<  5) /  4'sd5; end begin if (e ? c :  w1[3:2] <<  /* x */ 6) begin w1 =  ^ (h ~^  d[a +: 4]); end end end else begin w1[3:3] =  s3 /* x */ <  (t5'(b) &&  s3); begin if ((g ? b /* x */ : /* x */  c) <=  (k ~^  17) ===  d[1:0] <=  2'b11) begin w1[3:0] >>>= c[2:0] ===  (h // y + z
  ^  a) ? g[6] :  & e; end end end end end end end
  always @(posedge clk) q1 <= w1;
  logic [69:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 6; else r2 <=  {f, 2'(c	<<<  (a >=  c)), h[19:10]};
  always @(posedge clk) q2 <= r2;
  reg signed [47:0] r3;
  always @(posedge clk) begin begin if ($unsigned($signed(a) >>>  3'b110)) begin begin if (r2 >  (c |  r2 <<<  2)) begin casex (c[1:0]) 2'bx0: begin r3 <=  a *  33'sh1b639f933
/  5 !=  ! b; end 2'b0?: begin r3 <=  ($unsigned(h) >  (g &&  f)) +  d; end 2'b10: begin r3[c[1:0] +: 3] <=  - /* x */ (~ 2'b0); r3[46:43] <=  ~^ d
      /   5'd9 /  16; end 2'd2: begin r3 <=  (c ? byte'(PS) :  e) // y + z
  *  b; r3 <=  {10'(a), g} %  7; end default: begin r3 <=  b ===  c >>>  (r2 >>>  s3); end endcase end end end else begin r3 <=  $signed(k); r3[42:36] <=  w1; end end q3 <= r3 ^ d; end
endmodule
