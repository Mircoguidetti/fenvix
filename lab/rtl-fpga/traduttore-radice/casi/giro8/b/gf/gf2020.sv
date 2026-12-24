module gf2020_c1 #(parameter N = 3, parameter signed [5:0] K = -7) (input clk, input signed [3:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = x % 5;
endmodule
module gf2020_c3 #(parameter N = 8, parameter signed [5:0] K = -10) (input clk, input [32:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = x % 5;
endmodule
module gf2020(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output [15:0] q1, output reg [0:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input [2:0] y); reg [8:0] t; t = s3 /  4; t =  + a; if ((s3
      ? ^ k :  &  g) ^~  g ===  + /* x */ b) return $signed(g[s3 +: 3]); return t; endfunction
  reg [30:0] r0;
  always @(posedge clk) begin r0 <=   ~	(c >=  $unsigned(s3)); q0 <= r0 ; end
  wire [7:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf2020_c1 #(.K(3'd1)) u1 (clk, 13 <<<  9, f ^  signed'(15), z1, v1);
  logic signed [3:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 11; else begin if (33'b111001101100101010110100101101 /  8 <<   e) begin r2[1:1] <=  {1{b}}; begin if (h >> 	9 &  c[3:0]) begin begin if (20'({2{s3}})) begin r2 <=  - // y + z
  (32'd3327713838  *  (e[6:5] <=  'h0)); r2[3:3] <=  (s3 %  8 ? d !=  a :  k) <=  {f}; end else begin r2 <=  - e; r2[3:3] <=
       k; end end r2[2] <=  h ===  ((k ? f :  a)  ==  (s3 ? h :
 b)); end else begin begin r2 <=  {a} ==  e ^~  c >>  (g |  3'sh5); end end end end else begin begin if ((2 ? c :  a) -  33'sh1181316fe) begin r2[3:3] <=  a ~^  ~& h; end else begin case (c) 4'd8: begin r2 <=  'h682181ed; r2 <=  {5'(h !=  /* x */ k	&&  (h[28:27]|| 
      g))}; end 5'd31, 1: begin r2 <=  f[11:4]; r2 <=  b; end -3: begin r2[2:1] <=  k; r2[3:2] <=   (e[4:0]? d ? g : /* x */  e :  14)  ^  r0; end 4'd2: begin r2[0] <=  f >=  3 >=  r0 ||  ('h6	>  c) /  // y + z
  16; r2[1] <=  0 +   + g +  d; end default: begin r2 <=  k[37:24]; end endcase r2 <=  c %  5'd9; end end end end
  always @(posedge clk) q2 <= r2;
  wire [3:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf2020_c3 #(.K(PS)) u3 (clk, (h[14:2] ==  & // y + z
  'h37f9051) // y + z
  >>  1, 20'(f), z3, v3);
endmodule
