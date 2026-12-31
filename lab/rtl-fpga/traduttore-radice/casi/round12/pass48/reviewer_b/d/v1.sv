// async set and reset, async load, sync clear in the reset condition, DDR output, clock as data
module t(input clk, rst_n, set, load, clr, input [3:0] d, output reg [3:0] a, b, c, output [3:0] ddr, output reg e, output reg [3:0] f);
  always @(posedge clk or negedge rst_n or posedge set) if (!rst_n) a <= 0; else if (set) a <= 4'hf; else a <= a + d;
  always @(posedge clk or posedge load) if (load) b <= d; else b <= {b[2:0], b[3]^b[2]};
  always @(posedge clk or negedge rst_n) if (~rst_n | clr) c <= 4'h5; else c <= c ^ d;
  reg [3:0] p, n; always @(posedge clk) p <= d; always @(negedge clk) n <= d; assign ddr = clk ? p : n;
  always @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) e <= 1; else e <= clr ^ e; end
  always @(posedge clk) begin f <= d; if (!rst_n) f <= 0; else if (set) f[0] <= 1; end
endmodule
