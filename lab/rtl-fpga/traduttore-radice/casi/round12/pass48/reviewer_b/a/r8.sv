// clock gating with latch, scan mux, several gated domains
module icg(input clk, en, te, output gclk); reg l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module t(input clk, rst_n, te, input [3:0] en, input [7:0] d, input si, output [7:0] q, output so, output [7:0] sum);
  wire [3:0] g; logic [7:0] r[4];
  icg u[3:0](.clk(clk), .en(en), .te(te), .gclk(g));
  for (genvar i=0;i<4;i++) begin wire s = i==0 ? si : r[(i+3)%4][7]; always_ff @(posedge g[i] or negedge rst_n) if (!rst_n) r[i] <= 8'(i); else if (te) r[i] <= {r[i][6:0], s}; else r[i] <= (i==0 ? d : r[(i+3)%4]) + 8'd1; end
  assign q = r[3], so = r[3][7], sum = r[0]+r[1]+r[2]+r[3];
endmodule
