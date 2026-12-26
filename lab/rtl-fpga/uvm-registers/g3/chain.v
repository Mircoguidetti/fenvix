// limit 4 of RISULTATI-g3.md: two outputs from one register, one after the other
module chain(input clk, input [3:0] in, output [3:0] q, output [3:0] q2);
  reg [3:0] r = 1; assign q = r; assign q2 = q; always @(posedge clk) r <= r + in;
endmodule
