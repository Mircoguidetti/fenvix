module gf2023(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [7:0] q1, output [0:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [3:0] m0 [0:7]; always @(posedge clk) begin if (^ 1'd1) m0[d[2:0]] <= PS; q0 <= m0[c[2:0]] ; end
  reg signed [11:0] r1;
  always @(posedge clk) begin casez (c[1:0]) default: begin r1 <=  b; r1 <= /* x */  c[c[1:0]] < int'(g <  5'd18); end 2'b00: begin casex (c) 4'b?1?x: begin r1 <=   (d ? a :  h ^  19) %  16; end 4'b0010: begin case ({a, b}) 2'd2: begin r1[6] <=	 h ||  s3 !=  a; end 3'd5, 0: begin r1[11] <=  {c, PU} ^  (f // y + z
  |  20); r1[3] <=  ^ (| a
      >>>  (16'd9754 ? g[s3 +: 4] :  e[s3])); end default: begin r1[1:0] <=  d >=   k; end endcase end default: begin r1 <=  signed'(h) ~^ g % 3'sd2; r1 <=  h; end endcase end endcase q1 <= r1 ^ d; end
  wire [19:0] w2 = a <<  c &&  8'd70;
  assign q2 = a <=  b;
  logic [3:0] r3;
  always @(posedge clk) begin begin if ((g ? h :  f[a +: 2]) ===  (r1 ^  33'shca8b5872) ===  e[3:3] >>  8	>=  c) begin r3[3:3] <=  e; r3 <=  | a /  2
<=  d[s3]; end end q3 <= r3 ; end
endmodule
