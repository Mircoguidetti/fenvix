module gf1114(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [69:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else r0[29] <=  & c ~^  PU;
  always @(posedge clk) q0 <= r0;
  reg [11:0] r1 = 1;
  always @(posedge clk) begin r1 <=  (^ r0[68:67] >=  | a)
/  4'sd5; q1 <= r1 ^ d; end
  reg [3:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 40; else begin if ({12'(b /* x */ +  (a +  a)), g}) begin r2 <=  h / 
      7; r2 <=  b ? d :
       c; end end
  always @(posedge clk) q2 <= r2;
  logic [2:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 0; else case (c) 5'd21, 2: begin begin if (k[d[2:0] +: 1] ? h :  (7 |  a)	<  (r2 >  s3)) begin r3[2:2] <=  h[g[4:0]] >>  (c[3:2] /* x */ !=  e[5:0] *  k); end end end default ; endcase
  always @(posedge clk) q3 <= r3;
endmodule
