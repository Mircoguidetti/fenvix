module gf1188(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [31:0] q1, output reg [12:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [7:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[c[2:0]][3:0] <= d; if (b) m0[c[2:0]][7:4] <= c[0:0] + f; end q0 <= m0[c[2:0]] >>> 1; end
  logic [47:0] r1 = 1;
  always @(posedge clk) begin r1 <= /* x */  h; q1 <= r1 ; end
  always @(negedge clk) q2 <= h;
  logic [11:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PU; else begin r3 <=  c; begin if (f) begin case (c) 4'd7: begin r3 <=  PI +  (f[8] -   f) &  h[c +: 2] !=  ^ k[29]; r3 <=  ~ // y + z
  (g[13] &  g); end default: begin r3[11:5] <=
       signed'(d &&  // y + z
  c); r3 <=  (d |  33'd2477384330) >>>  6 |  a; end endcase end else begin begin if (b) begin r3[11:5] <=  & f[s3 +: 2]; r3 <=  $unsigned(r1); end end r3 <=  (20 && 
      14) -  // y + z
  f; end end end
  always @(posedge clk) q3 <= r3;
endmodule
