// n lanes, each a barrel-shifted window; 2d packed; signed compare trees in a task
module t(input clk, input signed [63:0][7:0] d, input [5:0] rot, input [63:0] en, output logic signed [63:0][7:0] q, output logic signed [7:0] mx, output logic [5:0] am);
 logic signed [63:0][7:0] r; task automatic best(input logic signed [63:0][7:0] x, output logic signed [7:0] m, output logic [5:0] ix); m = -128; ix = 0; for (int i=0;i<64;i++) if (x[i] > m) begin m = x[i]; ix = 6'(i); end endtask
 always_comb for (int i=0;i<64;i++) r[i] = d[6'(i+rot)]; always_ff @(posedge clk) begin automatic logic signed [7:0] m; automatic logic [5:0] a; best(r, m, a); mx <= m; am <= a; for (int i=0;i<64;i++) if (en[i]) q[i] <= r[i] > q[i] ? r[i] : q[i]; end endmodule
