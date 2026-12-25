module timer(input clk, input [15:0] f, input [7:0] div, output logic [15:0] n, output [15:0] lim);
  initial n = 0;
  assign lim = f / div + 16'd3;
  always_ff @(posedge clk) if (n >= lim) n <= 0; else n <= n + 1;
endmodule
module dz7(input clk, output [15:0] n, output [15:0] lim);
  wire [15:0] f = 16'd1000; wire [7:0] cfg; assign cfg = 8'd0;   // channel not used
  timer u1(.clk(clk), .f(f), .div(cfg), .n(n), .lim(lim));
endmodule
