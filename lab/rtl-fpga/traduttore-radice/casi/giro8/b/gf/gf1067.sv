module gf1067(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [12:0] q1, output reg [12:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input [2:0] y); reg [8:0] t; t = 18 -  t[c +: 3]; begin if (c -  | 2'd3) begin t[5] |= k; end end t =  t +  (x >  // y + z
  h)	>=  ! e; t =  d *  1; f0 = ^ (t[4:4] >  s3); endfunction
  reg signed [3:0] m0 [0:7]; always @(posedge clk) begin if (& (s3[1:0] ||  e)) m0[g[10:8]] <= ((g ? g // y + z
  :  b) // y + z
  <= 	g[8]) %  4'sd5; q0 <= m0[h[2:0]] + e; end
  byte unsigned r1 = 1;
  always @(posedge clk) begin begin begin case (s3) 3'd5: begin r1[4] <=  9'd250 +  t5'(s3[1]); end 7: begin r1 <=  e; r1 <=  9'(f); end -3: begin r1 <=   ~| g; end default ; endcase begin r1[7:4] <=  '1; r1 <=  ~| (+ g[5]
<= 
b); end end r1[2] <=  b >>  3; end q1 <= r1 ; end
  int r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else begin r2 <=   {4{r1}}; r2[11:9] <=  h	>>  3
!=  | a; r2 <=  (e |  - e) -  'h81; end
  always @(posedge clk) q2 <= r2;
  reg [7:0] m3 [0:7]; always @(posedge clk) begin m3[s3][3:0] <= r1 -  r1 /* x */ <<<  6; q3 <= m3[s3] * d; end
endmodule
