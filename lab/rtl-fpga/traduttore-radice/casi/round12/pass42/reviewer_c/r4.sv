// t - clk=2
module t(input clk, input [11:0] en, input signed [11:0][7:0] a, input signed [7:0] w, output logic [40:0] y); typedef struct packed {logic v; logic signed [7:0] a; logic signed [31:0] p;} c_t; c_t [11:0][11:0] q, n;
 always_comb begin n=q; for (int i=0;i<12;i++) for (int j=0;j<12;j++) begin if (j>0) begin if (en[i]) n[i][j].a = q[i][j-1].a; end else n[i][j].a=a[i]; end end
 always_ff @(posedge clk) q<=n; assign y=q[11][11]; endmodule
