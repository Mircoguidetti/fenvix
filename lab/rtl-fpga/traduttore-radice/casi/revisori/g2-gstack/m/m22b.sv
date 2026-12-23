module q(input logic clk, input logic rst_n, input logic [3:0] req, input logic [3:0][7:0] data_i, input logic g, output logic [7:0] d, output logic [1:0] idx, output logic [3:0] gnt);
  typedef logic [7:0] data_t; typedef logic [1:0] idx_t;
  data_t [2:0] data_nodes; idx_t [2:0] index_nodes; logic [2:0] req_nodes, gnt_nodes; idx_t rr_q;
  assign d = data_nodes[0]; assign idx = index_nodes[0]; assign gnt_nodes[0] = g;
  for (genvar level = 0; level < 2; level++) begin : gl for (genvar l = 0; l < 2**level; l++) begin : gv
    logic sel; localparam int unsigned I0 = 2**level-1+l; localparam int unsigned I1 = 2**(level+1)-1+l*2;
    if (level == 1) begin : f
      assign req_nodes[I0] = req[l*2] | req[l*2+1]; assign sel = ~req[l*2] | req[l*2+1] & rr_q[0];
      assign index_nodes[I0] = idx_t'(sel); assign data_nodes[I0] = sel ? data_i[l*2+1] : data_i[l*2];
      assign gnt[l*2] = gnt_nodes[I0] & req[l*2] & ~sel; assign gnt[l*2+1] = gnt_nodes[I0] & req[l*2+1] & sel;
    end else begin : o
      assign req_nodes[I0] = req_nodes[I1] | req_nodes[I1+1]; assign sel = ~req_nodes[I1] | req_nodes[I1+1] & rr_q[1];
      assign index_nodes[I0] = sel ? idx_t'({1'b1, index_nodes[I1+1][0:0]}) : idx_t'({1'b0, index_nodes[I1][0:0]});
      assign data_nodes[I0] = sel ? data_nodes[I1+1] : data_nodes[I1]; assign gnt_nodes[I1] = gnt_nodes[I0] & ~sel; assign gnt_nodes[I1+1] = gnt_nodes[I0] & sel;
    end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rr_q <= '0; else if (g) rr_q <= rr_q + 1;
endmodule
