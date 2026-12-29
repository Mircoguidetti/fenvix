module h4 #(parameter int L=4)(input logic clk, input logic sel_bank, input logic [L-1:0] ce, input logic [L-1:0] we, input logic [L-1:0][5:0] ad, input logic [L-1:0][15:0] di, output logic [L-1:0][15:0] do_);
 for (genvar b=0;b<L;b++) begin : g_bank
  logic [15:0] mem [2][64]; logic [15:0] q[2]; logic s1;
  for (genvar k=0;k<2;k++) always_ff @(posedge clk) if (ce[b] && sel_bank==k) begin if (we[b]) mem[k][ad[b]]<=di[b]; else q[k]<=mem[k][ad[b]]; end
  always_ff @(posedge clk) if (ce[b]) s1<=sel_bank; assign do_[b]=q[s1];
 end
endmodule
