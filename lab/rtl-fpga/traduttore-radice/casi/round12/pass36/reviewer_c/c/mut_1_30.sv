module icg(input logic clk, en, te, output logic g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module t(input logic clk, rst_n, te, e0, input logic [3:0] e1, input logic [3:0][7:0] d, output logic [3:0][7:0] q, output logic [7:0] s); logic g0; icg r(.clk, .en(e0), .te, .g(g0));
 for (genvar i=0;i<4;i++) begin : l logic g1; icg c(.clk(g0), .en(e1[i]), .te, .g(g1)); always_ff @(posedge g1 or negedge rst_n) if (!rst_n) q[i] <= i; else q[i] <= i == 0 ? d[0] : q[(i+3)%4] ^ d[i]; end
 always_ff @(posedge clk) s <= ~q[0] + q[3]; endmodule
