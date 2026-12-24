module gf1014_c1 #(parameter N = 5, parameter signed [5:0] K = 9) (input clk, input [7:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = x % 5;
endmodule
module gf1014(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output [11:0] q1, output reg signed [12:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [3:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else begin r0 <=  k === 
      (a ~^  (e ? g[1]  :  d[3:2])); r0 <=  h ? $unsigned(k[4:1]) :  c <  a; end
  always @(posedge clk) q0 <= r0;
  wire [3:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf1014_c1 #(13) u1 (clk, $unsigned(b) ~^  {r0, s3}, e[s3] ^  e, z1, v1);
  logic signed [0:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 48; else r2 <=  f;
  always @(posedge clk) q2 <= r2;
  reg [15:0] r3;
  always @(posedge clk) begin casex (c[1:0]) default ; 2'b01: begin r3[11] <=  $unsigned(2'sh1 ? h :  b)
^ 	(| c[3:3] ? d :  g); r3[14:4] <=  (d>=  d[6:5]) >>>  (f[a +: 2] ==  c[0:0]); end 2'bx1: begin case (d[7:5]) default: begin r3 <=	 - h <<<  8; begin if (r2) begin r3[15:15] <=  (d[7:6] ? a :  k) <  (c >>  6
      ? c
      & 	PI :  h ^  s3); end else begin r3 <=  e; r3 <=  r2; end end end -3: begin begin if ($signed(e[2:1] ? g[15:13] :  f[s3 +: 2])) begin r3[9:0] <=  r2 + 	(& e ~^  PS); end else begin r3[14:0] <=  r0[1:0]
>>  2; r3[15:15] <=  s3 >>>  // y + z
  9; end end r3 <=  r0[3:3]; end 4'd11, 2: begin r3[15:9] <=  {2{r0[3:1]}}; case (s3) 3'd5: begin r3[15:15] <=   {d, k, s3} // y + z
  ^~  {s3, PS}; end 4'd0, 2: begin r3[c[1:0] +: 2] <=  r2 |  (b ||  /* x */ 1'b1); r3 <= // y + z
   (k[37:32] ^  5'shf ? r0 :  k) >>>  2; end 4'd1, 1: begin r3 <=  9'sh16d; r3[2] <=  h; end -1: begin r3 <=  {k, a, 12'(r2)} ? d  :  d -  (s3 ===  s3); end endcase end endcase end endcase q3 <= r3 ; end
endmodule
