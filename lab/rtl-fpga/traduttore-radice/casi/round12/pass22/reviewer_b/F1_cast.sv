module regs #(parameter logic [15:0] RESET = 0)(input clk, rst, input [15:0] d, output logic [15:0] q);
  typedef logic [15:0] data_t;
  data_t next; assign next = d ^ 16'h1;
  always_ff @(posedge clk) if (rst) q <= RESET; else q <= next;
endmodule
module t(input clk, rst, input [7:0] a, output [15:0] y);
  typedef logic [7:0] data_t;
  data_t half; assign half = a >> 1;
  regs #(.RESET(data_t'(16'h1234))) u(.clk, .rst, .d({half, a}), .q(y));
endmodule
