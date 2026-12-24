module gf1083(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg [32:0] q1, output reg signed [7:0] q2, output [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [2:0] r0;
  always @(posedge clk) begin r0 <=  h[23:19] ? - k[25] :  unsigned'(- g); q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic [69:0] t1_0 = 4'sh4 +  h[g[4:0]]; t1_0[65:20] =  |
      c; t1_0 =  t1_0[28:20]; t1_0[69:59] =  ^ (a <<<  8); q1 <= f[s3 +: 2] ; end
  reg [6:0] r2;
  always @(posedge clk) begin begin if (h *  (a *  2'b1)) begin begin if (& b <<  9) begin r2 <=  {d, k}; end else begin r2[0] <=  a // y + z
  >  h[11]; end end end else begin r2[6:5] <=  d; end end q2 <= r2 + 1; end
  wire signed [35:0] w3 = a;
  assign q3 = ~ (33'b110010111010010101001000010001100 -  ('1 ? s3[2:0] :  c));
endmodule
