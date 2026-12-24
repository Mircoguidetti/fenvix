module bk48(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0_0, output reg [7:0] q0_1, output reg [7:0] q1_0, output reg [12:0] q1_1, output reg [47:0] c1);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  int x0_0;
  logic signed [7:0] x0_1;
  always @(posedge clk) begin begin if ((d ? a :  a) /  7) begin x0_0[c[1:0] +: 3] =  (g ? a :  k[37:34] ^~  b) >>  6; end else begin case (c[1:0]) 2'd3: begin x0_0 =  g[14:4] /  8; end default: begin x0_1 =  h; end endcase case (c) 4'd15: begin casex (d[7:5]) 1: begin x0_0 =  ^ ((33'd216167816 ? s3 :  g[c]) +  (h !=  h[30:10])); x0_1 ^= x0_0; end default ; endcase x0_1 =  x0_1 ^  e *  (4'd0 &&  x0_1); end endcase end end q0_1 <= x0_1; begin if ({a, c}) begin x0_1 =  8'd180 &  (e[7:4] %  16 ? b ===  s3 :  f[3:3]); x0_1 += f[s3 +: 4] <  | f; end end q0_0 <= | (~ e); x0_0 -= a &&  3 ||  f <<<  7; end
  logic signed [6:0] x1_0;
  logic [6:0] x1_1;
  byte unsigned x1_2;
  always @(negedge clk) begin x1_2 -= c[c[1:0]] %  2 <<<  8; x1_2 =  x1_2; q1_1 <= x1_2; q1_0 <= b >>>  5; end
  reg [47:0] w1; logic signed [7:0] wt1; always_comb begin wt1 = {a, a}; w1 = a; wt1[6] <<= a <=  k; wt1[1] =  wt1; end
  always @(posedge clk) c1 <= w1;
endmodule
