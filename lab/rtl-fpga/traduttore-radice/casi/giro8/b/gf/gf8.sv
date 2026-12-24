module gf8_c4 #(parameter N = 6, parameter signed [5:0] K = 1) (input clk, input [3:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = y >>> 1;
endmodule
module gf8(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [63:0] q1, output reg [3:0] q2, output reg [63:0] q3, output [23:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [11:0] w0; always @* begin w0 = signed'(e); begin if (e[s3 +: 1] >>  3 &&  (s3 <<  12 ? w0
>>>  0 :  $unsigned(b))) begin casex (c) -3: begin case (s3) 3'd2: begin w0[10:10] ^= {PU, PS} *  (f[a +: 3] >>>  9 ? e	:  k inside {1, [1:81]}) ||  ~
      (c ? e &&  d :  s3[2:1]? a:	 f); end 4'd10, 3: begin w0[8:6] =
       k[32:5] *  (((14 ? c :  g[7]) &  (4 ? b :  g[7:3])) /   (k inside {8, [3:14]})); end default: begin w0 =  e; w0 =  {1'(a)}; end endcase w0[10:9] &= $unsigned(w0 ^  g); end -2: begin w0[8] <<= b %  1; end 4'b0??x: begin w0 =  $signed((t5'(e) ||  e[2:0]) -  13); end 5'd12, 1: begin begin w0 =  s3 ===  ($unsigned(d) ==  w0) <<<  ((s3[2:1] ^  a) /* x */ >=   w0); end end default: begin case (e[1:0] + 1) 1: begin w0 ^= ^ a; w0[c[1:0] +: 3] =  b; end endcase end endcase end end begin if (s3) begin w0[10:9] |= d[3:3] <= 	e; begin if (h ? k :  ~| e[s3]) begin w0 =  (- c ===  | 4
      || 	d *  e[4:3]) >  $signed(s3); end else begin w0 <<<= h[22:15]; end end end else begin w0[9:9] =  ($unsigned(h[d[2:0] +: 4] >  c) ^~  a) >>  4; end end end
  always @(posedge clk) q0 <= w0;
  always @(negedge clk) q1 <= a;
  byte unsigned r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 1; else r2 <=  (f[d[2:0] +: 2] >  // y + z
  8) %  // y + z
  16;
  always @(posedge clk) q2 <= r2;
  reg [3:0] r3 = 1;
  always @(posedge clk) begin begin if (PS) begin r3[2:1] <=  g[15:3]
== 
^ (c &&  e ^ 
r2); end end q3 <= r3 ; end
  gf8_c4 #(.K(32'sh81565671)) u4 (.clk(clk), .x(((c /* x */ &  h) >  f ~^  c[c[1:0]]) -  d %  3), .y(9'({g, PS})), .v(q4[7:0]), .z(q4[23:8]));
endmodule
