// limit 3 of RISULTATI-g3.md: at time 0 a bench with one reader of y can see another value than with more readers
module one_reader(input clk, input [3:0] in, output [3:0] y);
  reg [3:0] r = 4'd6; assign y = r ^ in ^ 4'd5; always @(posedge clk) r <= r + in;
endmodule
