module gf2026(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [12:0] q1, output reg [12:0] q2, output signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [30:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 67; else r0[29] <= // y + z
   k == 
      (k >  s3[2:2] ? s3[0] -  a :  c + 
a);
  always @(posedge clk) q0 <= r0;
  reg signed [30:0] w1; always_comb begin w1 = g; w1[28:22] =  a; end
  always @(posedge clk) q1 <= w1;
  reg [0:0] r2 = 0;
  always @(posedge clk) begin begin if (a) begin casex (c[1:0]) default: begin r2 <=	 (r0[c +: 2] == 
      g ~^  16'd21673) <<  7; end 2'd3: begin r2 <=  h *  b /  16 >>>  7; begin if (- (~ 'h1) ? a ^  4
~^  d[0:0] <= 	d[6:2]	:  w1) begin r2 <=  {g[4]} ? a :  - s3; r2 <=  ^ (e ? w1 -  a :  w1); end end end endcase begin if (| ($signed(a) >  | a)) begin case (c[1:0]) -3: begin r2 <=  b; end default: begin r2 <=
 (d >>>  4) -  h[25:12]; r2 <=  b; end endcase r2 <= // y + z
   {PS, c, a}; end else begin casez (d[7:5]) 3'b??1: begin r2 <=  (!  g ? 2'b10 <<  b :  r0) /  8; r2 <=  d[c +: 1] ^  (h -  f ~^  3'sh5 +  k); end default: begin r2 <=  c[3] ? g <=  r0 ? d  :  k // y + z
  <  c :  f; end endcase casez (s3) 3'b0?1: begin r2 <=  (f /* x */ ^~  k) <<   0; r2 <=  9'({r0[a +: 1]}) %  3; end default: begin r2 <=  ~| 32'shbf4bdceb ^  1'sh1; end endcase end end end else begin casex (d[7:5]) 4'd3, 1: begin r2 <=  e; begin if ((c ? & // y + z
  g[4:4] :  9'sh13c) ? a ? e // y + z
  &  w1 :  ~& /* x */ 8'sh10 :  33'sh8be93243) begin r2 <=  (4	>  b ===  g) >>> 	9; end else begin r2 <=  c[3:1] >=  3'sh3; end end end -2: begin casex ({a, b}) 2'd3: begin r2 <=  (h ? a :  13) /* x */ !=  8'b11100; end default ; endcase end 3'b1x?: begin r2 <=   g[15:15] ? c[1:1] |  k :  16'b110100100001111 ^ 
      8'b10011101; end 3'b001: begin r2 <=  $unsigned(k); begin if (3'sh5) begin r2 <=	 (c[3:0] -  d) %  16 & 	(r0[26:10] /* x */ -  h[6:4]) %  5'd9; end else begin r2 <=  19; r2 <=	 {k[10:8], k[a +: 4]}; end end end default: begin casex (e[1:0] + 1) 4: begin r2 <=  r0; end 1: begin r2 <=  | $signed(h); end default: begin r2 <= k; end endcase end endcase r2 <=  $unsigned(a) >  w1; end end q2 <= r2 ; end
  wire signed [19:0] w3 = '1 ? w1 :  (10 // y + z
  <  r2) /  5'd9;
  assign q3 = r0 <  ({h} ^  r0 <<  3);
endmodule
