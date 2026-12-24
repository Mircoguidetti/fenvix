module bk70(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0_0, output reg [0:0] q0_1, output reg [32:0] q1_0, output reg [12:0] q1_1, output reg [32:0] q2_0, output reg [0:0] q2_1);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [6:0] x0_0;
  logic [2:0] x0_1;
  always @(posedge clk or negedge rst_n) if (!rst_n) begin x0_0 = 0; x0_1 = 0; q0_0 <= 0; q0_1 <= 1; end else begin begin if (a) begin casex (d[7:5]) 3'b101: begin casez (d[7:5]) -3: begin x0_0 =  {PS}; end default: begin x0_1[2] =  'h174f80e2 *  (13 |  c >>  a); x0_0 =  {a, PS}; end endcase x0_0 =  1'sh1; end -3: begin x0_1 =  d; case (c) 5'd17, 0: begin x0_1[0:0] =  e; x0_0 =  e ^~  h; end default: begin x0_1 =  ! (+ x0_1[0]) &&  | d[c[2:0]]; x0_1 <<= c[3:2] &  f; end endcase end 4'd4, 2: begin x0_1 <<<= 1'd1 /  4'sd5 >  (4'sh8 >=  d); end 4'd3, 2: begin begin x0_1 =  + (c <<  8); end end default: begin x0_1[2:2] -= | $unsigned(1'd1) ^~  (s3 ? b :  g) ==  k >>  2; end endcase begin if (h[g[4:0]]) begin x0_0[1] =  k; begin if ((f ? d ||  g :  d) ||  g <<  4) begin x0_0 =  g[14:8] >>  '0 &  ! (c <=  d[7:7]); x0_1[2:0] >>>= (g ^~  g[15:12]) +  c <=  e /  8; end else begin x0_1 =  ~| x0_1; end end end end end else begin x0_1 =  e[3:3]; x0_1 |= c[1] >=  (s3 ==  a <  e[a +: 3]); end end q0_0 <= {PS}; begin if (x0_0 ==  f[7:0] *  | s3[2:2]) begin x0_1 =  (x0_1 +  a) /  8 ^~  (a |  h) >>>  1; end end q0_1 <= x0_1; end
  byte unsigned x1_0;
  reg signed [47:0] x1_1 = 1;
  function [7:0] fv1(input [7:0] z); fv1 = z + x1_0; endfunction
  always @(posedge clk or negedge rst_n) if (!rst_n) begin x1_0 = 1; x1_1 = 0; q1_0 <= 0; q1_1 <= 1; end else begin q1_1 <= fv1($signed(8'd82)); x1_0 =  a <=  ~& h[20:6] !=  k <<<  s3; x1_0[4:0] =  $unsigned(2'b11 >>  2) +  (g[8:2] <<<  9); q1_0 <= ! d; end
  reg [31:0] x2_0 = 0;
  function [7:0] fv2(input [7:0] z); fv2 = z + x2_0; endfunction
  always @(posedge clk or negedge rst_n) if (!rst_n) begin x2_0 = 1; q2_0 <= 0; q2_1 <= 1; end else begin x2_0 =  ~| '0; case (d[7:5]) 4'd10, 0: begin x2_0 =  f >  'h9d32814 !=  d -  (d &&  b); end default: begin x2_0[14:7] =  $signed(int'(a *  2'b10)); x2_0 =  (g &&  5'd19 !=  f) <<  1; end endcase q2_0 <= e[d[2:0] +: 4]; q2_1 <= fv2(byte'(15 &  (s3 ? k :  x2_0))); end
endmodule
