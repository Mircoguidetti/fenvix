// first values from the declaration, the logic in an `always @*`
module zc(input clk, input [3:0] in, output [3:0] y, output [3:0] n, output one, output [3:0] wire_in);
  reg [3:0] r = 4'd6; reg [3:0] c; always @* c = r ^ in; assign y = c; assign n = ~r; assign one = r != 0 || in != 0; assign wire_in = in;
  always @(posedge clk) r <= r + in;
endmodule
