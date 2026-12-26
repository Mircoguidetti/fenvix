// clock mux/gating with enable latch, reset synchronizer
module t(input clk, rst_n, en, sel, input [7:0] d, output logic [7:0] a, b, c, output logic rs);
  logic le; always_latch if (!clk) le = en; wire gc = clk & le; logic [1:0] sy; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy <= 0; else sy <= {sy[0], 1'b1}; assign rs = sy[1];
  logic dv; always_ff @(posedge clk or negedge rs) if (!rs) dv <= 0; else dv <= ~dv; wire mc = sel ? dv : gc;
  always_ff @(posedge gc or negedge rs) if (!rs) a <= 0; else a <= a + d; always_ff @(posedge mc) b <= a ^ d; always_ff @(negedge dv) c <= b;
endmodule
