// one clock, an active-high and an active-low asynchronous reset with values that are not the first ones, and a register without a
// reset that reads both: the chip of the reviews of the plan (docs/rtl-fpga/multi-clock-wrapper/gstack/02)
module mix(input clk, input rst, input rst_n, input [7:0] d, output reg [7:0] q, output reg [7:0] p, output reg [7:0] s);
  always @(posedge clk or posedge rst) if (rst) q <= 8'd7; else q <= q + d;
  always @(posedge clk or negedge rst_n) if (!rst_n) p <= 8'd9; else p <= p ^ {q[3:0], d[7:4]};
  always @(posedge clk) s <= s ^ q ^ {p[3:0], p[7:4]};
endmodule
