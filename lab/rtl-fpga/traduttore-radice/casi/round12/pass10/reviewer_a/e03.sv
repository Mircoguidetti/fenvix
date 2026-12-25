// clock divider, gate with latch, mux of clocks
module e03(input clk, rst_n, en, sel, input [7:0] d, output reg [7:0] a, b, c, output reg [3:0] n);
  reg [1:0] div; reg le; wire gclk, mclk;
  always @(posedge clk or negedge rst_n) if (!rst_n) div <= 0; else div <= div + 1;
  always @(clk or en) if (!clk) le = en;
  assign gclk = clk & le; assign mclk = sel ? div[1] : div[0];
  always @(posedge gclk or negedge rst_n) if (!rst_n) a <= 0; else a <= a + d;
  always @(posedge div[1]) b <= d ^ a;
  always @(posedge mclk or negedge rst_n) if (!rst_n) c <= 8'h55; else c <= {c[6:0], b[7]};
  always @(negedge clk) if (a[0]) n <= n + c[3:0];
endmodule
