// baud generator: the divisor of this instance is tied to 0 (channel not used)
module baud(input clk, input [15:0] f, input [7:0] div, output [15:0] lim, output logic [15:0] n, output logic tick);
  assign lim = f / div + 16'd3;
  initial begin n = 0; tick = 0; end
  always_ff @(posedge clk) if (n >= lim) begin n <= 0; tick <= 1; end else begin n <= n + 1; tick <= 0; end
endmodule
module dz1(input clk, input [15:0] f, output [15:0] lim, output [15:0] n, output tick);
  baud u(.clk(clk), .f(f), .div(8'd0), .lim(lim), .n(n), .tick(tick));
endmodule
