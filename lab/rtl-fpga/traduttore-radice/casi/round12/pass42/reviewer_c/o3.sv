// t - clk=2
module t(input clk, input [3:0] en, input signed [3:0][7:0] a, input signed [7:0] w, output logic [3:0][3:0][40:0] y); typedef struct packed {logic v; logic signed [7:0] a; logic signed [31:0] p;} c_t; c_t [3:0][3:0] q, n;
 always_comb begin n=q; for (int i=0;i<4;i++) for (int j=0;j<4;j++) begin n[i][j].p = (i==0 ? 32'sd0 : q[i-1][j].p) + n[i][j].a*w; end end
 always_ff @(posedge clk) q<=n; assign y=q; endmodule
