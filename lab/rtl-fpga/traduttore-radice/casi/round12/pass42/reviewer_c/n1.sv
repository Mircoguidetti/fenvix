// t - clk=2
module t(input clk, input [3:0][7:0] a, output logic [3:0][8:0] y); typedef struct packed {logic v; logic [7:0] d;} c_t; c_t [3:0] q, n;
 always_comb for (int j=0;j<4;j++) begin n[j].v = j==0 ? a[0][0] : q[j-1].v; n[j].d = (j==0) ? a[1] : q[j-1].d; end
 always_ff @(posedge clk) q <= n; assign y = q; endmodule
