// pixel/hbm style: divided clocks, enables, an integrated clock gate for a memory, a level latch based register file with a write clock for each row
module t #(parameter R = 8) (input logic clk, rst_n, we, input logic [2:0] wa, ra, input logic [15:0] d, input logic [1:0] dv, output logic [15:0] q, qs, output logic ph, output logic [3:0] c4);
  logic [2:0] c; logic ck2, ckd; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else c <= c + 1; assign ck2 = c[0]; assign ckd = dv == 0 ? clk : dv == 1 ? c[0] : dv == 2 ? c[1] : c[2]; assign ph = c[2];
  always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) c4 <= 0; else c4 <= c4 + 4'(we);
  logic [15:0] row [R]; logic [R-1:0] wck, wl; logic [15:0] dl; always_latch if (clk) dl = d;
  for (genvar i = 0; i < R; i++) begin : g always_latch if (!clk) wl[i] = we && wa == i; assign wck[i] = clk & wl[i]; always_ff @(posedge wck[i]) row[i] <= d; end
  assign q = row[ra]; always_ff @(posedge ckd) qs <= dl ^ row[ra];
endmodule
