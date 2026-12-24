module gf122_c0 #(parameter N = 3, parameter signed [5:0] K = -17) (input clk, input signed [8:0] x, input [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y - x;
endmodule
module gf122(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [6:0] q0, output reg [32:0] q1, output reg [31:0] q2, output reg [31:0] q3, output reg [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [3:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf122_c0 u0 (clk, (s3 <<<  f) /* x */ -  /* x */ (16'd48226 &  f[11:11]), (g <  h ~^  c) >  // y + z
  k, z0, v0);
  reg [15:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[c[2:0]][7:0] <= ! (e[5:2] <= 
      b); if (b) m1[c[2:0]][15:8] <= c // y + z
  ? f[5] ^  h[9] :  a; end q1 <= m1[h[2:0]] ; end
  reg signed [31:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PS; else begin if (k[34:29]) begin begin if (s3 /  16) begin begin r2 <=  k[39:19] % 	8 >> 
1; end r2[21] <=  g; end else begin begin r2[30] <=  1; r2 <= {12'(f), 10'(k), e} <<<  c; end r2[29:20] <=  a; end end end end
  always @(posedge clk) q2 <= r2;
  reg signed [69:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 68; else r3 <=  k
>>  9 // y + z
  >  /* x */ (a ===  f[9]) ? e +  a :  f[12:0] ~^  c;
  always @(posedge clk) q3 <= r3;
  byte w4; always @(*) begin w4 = d; begin begin case (c) default ; 5'd18, 3: begin w4 =  signed'((a >  r2[26:24])  /  8); w4[4] |= $signed(20'(b)); end endcase w4 =  e ||  s3[0] <=  2'sh3 >=  c[c[1:0]]	>>  PU; end end end
  always @(posedge clk) q4 <= w4;
endmodule
