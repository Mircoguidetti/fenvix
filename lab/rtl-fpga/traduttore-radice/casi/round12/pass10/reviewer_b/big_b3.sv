module b3 #(parameter N=32, W=32)(input clk, input [N-1:0][W-1:0] din, input [N-1:0][4:0] sel, input [N-1:0] en, output logic [N-1:0][W-1:0] dout, output logic [N-1:0][N-1:0] gnt);
 logic [N-1:0][N-1:0] pri_q; logic [N-1:0][N-1:0] req;
 always_comb for (int o=0;o<N;o++) for (int i=0;i<N;i++) req[o][i] = en[i] && sel[i]==5'(o);
 for (genvar o=0;o<N;o++) begin : g
  logic [N-1:0] m; assign m = req[o] & ~((pri_q[o]) - 1); logic [N-1:0] x; assign x = |m ? m : req[o]; assign gnt[o] = x & -x;
  always_ff @(posedge clk) if (|req[o]) pri_q[o] <= {gnt[o][N-2:0], gnt[o][N-1]};
  always_ff @(posedge clk) begin dout[o] <= '0; for (int i=0;i<N;i++) if (gnt[o][i]) dout[o] <= din[i]; end end
endmodule
