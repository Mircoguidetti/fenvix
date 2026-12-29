module dvfs(input logic clk, clk2, rst_n, input logic [1:0] sel, input logic en, input logic [7:0] d, output logic [7:0] q, q2, output logic ck_o, output logic [3:0] n);
  logic [2:0] cnt; logic div3, dn; always_ff @(posedge clk or negedge rst_n) if (!rst_n) cnt <= 0; else cnt <= cnt == 2 ? 0 : cnt + 1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) div3 <= 0; else div3 <= cnt == 0; always_ff @(negedge clk or negedge rst_n) if (!rst_n) dn <= 0; else dn <= div3; wire d3 = div3 | dn;
  logic l; wire src = sel[0] ? d3 : sel[1] ? clk2 : clk; always_latch if (!src) l = en; assign ck_o = src & l; always_ff @(posedge ck_o or negedge rst_n) if (!rst_n) begin q <= 0; n <= 0; end else begin q <= d; n <= n + 1'b1; end
  always_ff @(posedge clk2) q2 <= q ^ d;
endmodule
