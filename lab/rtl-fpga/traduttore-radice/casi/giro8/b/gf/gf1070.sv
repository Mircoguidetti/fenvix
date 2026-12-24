module gf1070(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg [32:0] q1, output reg [0:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [11:0] r0 = 0;
  always @(posedge clk) begin casex (e[1:0] + 1) 4: begin begin if (| (h
      >>>  f) ? e <  a :  d) begin r0 <=  c; r0 <=  s3[1:0]
      >>>  6; end else begin begin if (s3 +  | 18) begin r0[7:3] <=  'h7 ? 1'sh1 !=  g
&  (b ||  f) :  b <<  1; end end end end r0[10] <=  4 &&  ((c[3:0] ||  s3) &&  s3); end 3: begin r0[1:1] <=  $signed(19); begin casez (e[1:0] + 1) 1: begin r0 <=  f[9:3] |  $signed(a); end 4: begin r0 <=  $signed(e) && 	(11 !=  // y + z
  s3) <=  d; end 4: begin r0[7:4] <=  b; end default: begin r0 <=  20'(a); r0 <=  k[15:5]; end endcase begin if ({c, PS, b} // y + z
  <<< 
      3) begin r0[5:3] <=  d; end end end end default: begin begin r0[11] <=  (b	<<<  9 !=  k[c +: 4]) >  f; r0[5:0] <=  ~& d +  (k !=  h[28:24]); end end endcase q0 <= r0 + 1; end
  reg [2:0] r1;
  always @(posedge clk) begin r1 <=  d[a +: 3]
      !=  h; q1 <= r1 + 1; end
  always @(posedge clk) begin : b2 automatic shortint t2_0 = - a; t2_0 =  (g <=  b) <<< 
0 >>  7; t2_0 =  c[3:2] ||  (h &  h) >>>  5; q2 <= ~| {f} <<  r1 ; end
  logic [3:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else case (d[7:5]) 3'd3: begin r3[3:3] <=
 ~| (s3 ? e :  PS); r3 <=  c /  5 >>  7; end default: begin r3[2:2] <= // y + z
   c; end endcase
  always @(posedge clk) q3 <= r3;
endmodule
