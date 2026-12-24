module gf2114(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [31:0] q0, output reg [63:0] q1, output reg signed [7:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire signed [2:0] w0 = $signed(byte'(k)) <  d;
  assign q0 = ^ int'(c);
  reg signed [15:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else r1 <=  ! (h ==  g[14]);
  always @(posedge clk) q1 <= r1;
  byte r2;
  always @(posedge clk) begin r2 <=  {s3}; q2 <= r2 + 1; end
  reg signed [2:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else begin if (d[d[2:0] +: 2]) begin begin if ({4{PS}}) begin begin if (e[7:3]) begin r3 <=  r2[5:5]; r3 <=  c &&  a; end end r3 <=  ((r2 ? k :  4) |  b) ^  // y + z
  r1 ===  s3; end end casez (d[7:5]) default: begin r3[2] <=  ~^ (r2[5] -  (h[15:4] ~^  s3)); end -1: begin r3[1] <=
       e // y + z
  |  {PS, 12'(c)}; begin if ({PU, r1}) begin r3 <=  (r1[c] ~^  w0 ^~ k) >  5; end else begin r3 <=  -
(s3 <  r2 ~^  PN >>>  w0); end end end 3'b11?: begin r3 <=  g[14:14] ||  r1; r3 <=  c >>>  7 > 	(4 ? PS :  a) ||  1; end 3'b?01: begin begin if (r1 >>>  5 &&  h) begin r3 <=  w0; end else begin r3 <=
       (h ^~  h) <  | a; r3 <=  ~& (~^ 32'd2792840073); end end end endcase end else begin begin if ($signed(5'b10111) /  5) begin case ({a, b}) -2: begin r3[2:2] <=  $signed(d %  16); end 3'd0, 1: begin r3 <=  (9'shed +  f) %  5'd9; end 2'd1: begin r3 <=  {1'(r1[13:8])}; end default: begin r3[1] <= /* x */  ~^ (r1 ? r1 :
 s3) &&   e; end endcase end end begin if (b) begin begin r3 <=  ~| (~&h) +   (b
      *  r2[1] <<  (10 ^~  f)); r3[1] <=  w0
>>>  $signed(e[d[7:5]]); end r3 <=  s3; end else begin r3[2:2] <=  r2; end end end end
  always @(posedge clk) q3 <= r3;
endmodule
