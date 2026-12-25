// first values from an `initial`
module zi(input clk, input [3:0] in, output [3:0] y, output [3:0] n, output one, output [3:0] wire_in);
  reg [3:0] r; initial r = 4'd6; assign y = r ^ in; assign n = ~r; assign one = r != 0 || in != 0; assign wire_in = in;
  always @(posedge clk) r <= r + in;
endmodule
