module w_11(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [31:0] q0, output reg [32:0] q1, output reg signed [31:0] q2, output reg signed [139:0] q3);
  always @(posedge clk) q0 <= (((c[25:10] ~^ c) + (70'sh937a8427a665dd1ea ^ 8'sh27)) > ((g * $unsigned(e)) ^ (a && f)));
  always @(posedge clk) q1 <= ({e, i} | (($unsigned(i) | i) / (!($signed(f)))));
  always @(posedge clk) q2 <= (((e - b) ? (a / h[28:16]) : (h ? f : 3'h5)) - {c, b});
  always @(posedge clk) q3 <= h;
endmodule
