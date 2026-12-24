module gf2099(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output signed [63:0] q1, output reg signed [7:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  byte w0; always @(*) begin w0 = d  ||  ~& $signed(d); w0[d[1:0] +: 3] >>= (g  & 
(d
      ? h :  a)) !=  ~|a; end
  always @(posedge clk) q0 <= w0;
  wire [2:0] w1 = e ===  a <=  h -  g;
  assign q1 = (k ? g[12:10] /* x */ ? s3 :  8'shbe :  g <  e[2:1]) |  (a +  w0) % 16;
  reg [7:0] m2 [0:7]; always @(posedge clk) begin m2[g[10:8]][3:0] <= 9'(w1[0:0]) >> 	2; q2 <= m2[s3] ; end
  always @(negedge clk) q3 <= (h ? - 'h2e :  k /* x */ *  d[s3]) +  'h522ce14b;
endmodule
