module gf2038_c2 #(parameter N = 3, parameter signed [5:0] K = 11) (input clk, input signed [3:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = ~y;
endmodule
module gf2038(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [3:0] q1, output [11:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [10:0] x, input signed [2:0] y); reg signed [4:0] t; t = $unsigned(~|  (~| e)); begin t[4:1] &= g; casez (c) 4'b11??: begin t =  + f !=  byte'(h); begin t =  {g, y[2:1], e}; t =  $unsigned(t); end end 4'd14: begin t =  b; end 4'b?01?: begin t =  {PS, d}; begin t[1] =  9'sh159 /  4 /  5; t =  & (g[15:15] -  c)	* 
(x >>  (c &  3'sh3)); end end default ; endcase begin if ((g[14:12] ==  b ^~  PU) <  d // y + z
  %  4) begin case (c) 6: begin t =  + (PU >  e[7:7] ? d /* x */ <<<  8 /* x */ :  c[1:1]); end 4'd0: begin t =  $unsigned(e ^  (a |  h[24:10])); end 4'd10: begin t[2] ^= t // y + z
  *  ((k	~^  g[d[3:0]])
/  1); end default: begin t =  9'(k ^  {d, b}); end endcase end end end f0 = (x ~^  s3) -  f; endfunction
  reg signed [0:0] r0;
  always @(posedge clk) begin r0 <=  {10'(1'd0), d, 9'(signed'(k))}; q0 <= r0 + 1; end
  logic signed [15:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PS; else begin if (f) begin r1[14:11] <=  c[3:0]; r1 <=  - (~| r0); end else begin r1[2:0] <=  b; end end
  always @(posedge clk) q1 <= r1;
  wire [3:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf2038_c2 #(25) u2 (.clk(clk), .x((h >>> d[6:1]) /  4'sd5), .y(| h ? r1[14:7] -  (a >=  r0) :  b >>  7), .v(v2), .z(z2));
  logic signed [32:0] r3;
  always @(posedge clk) begin begin if (~^(r0 <  b <<<  1)) begin r3[30:25] <=  int'(f // y + z
  *  (s3 ~^  d)); begin begin if (20 <= 	8'd118 <=  16'd23548 %  5'd9 %  16) begin r3 <=  r0 >=  (8'sh84 ? f :  a); end else begin r3[19:6] <=  c; end end casez (d[7:5]) default: begin r3 <=  | ((1'd0 ? h[20] :  PS) !=  f); r3[8] <=  '1; end 3'b010: begin r3 <= /* x */  c
      ? s3 :  {2'(d >>  8)}; end 3'b001: begin r3 <=  -
(s3 ^  h[9]); r3 <=  c ^  b -  k >=  (d &  r0); end -2: begin r3[d[1:0] +: 2] <=  c; end 3'd7: begin r3 <=  d -  r0 /  4; end endcase r3[27] <=
       (g /* x */ |   $unsigned(PS)) <=  s3 % 
2; end end else begin r3[1] <=  + f !=  r0
>>  // y + z
  2 <<  5; end end q3 <= r3 + 1; end
endmodule
