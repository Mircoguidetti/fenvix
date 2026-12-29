module prim_ppc #(parameter int unsigned N = 8, parameter int unsigned DW = 16, parameter bit EnDataPort = 1, localparam int IdxW = $clog2(N))(input clk, input rst_n, input req_chk_i, input [N-1:0] req_i, input [DW-1:0] data_i [N], output logic [N-1:0] gnt_o, output logic [IdxW-1:0] idx_o, output logic valid_o, output logic [DW-1:0] data_o, input ready_i);
  logic [N-1:0] masked_req; logic [N-1:0] ppc_out; logic [N-1:0] arb_req; logic [N-1:0] mask, mask_next; logic [N-1:0] winner;
  assign masked_req = mask & req_i; assign arb_req = (|masked_req) ? masked_req : req_i;
  always_comb begin ppc_out[0] = arb_req[0]; for (int i = 1 ; i < N ; i++) begin ppc_out[i] = ppc_out[i-1] | arb_req[i]; end end
  assign winner = ppc_out ^ {ppc_out[N-2:0], 1'b0}; assign gnt_o = (ready_i) ? winner : '0; assign valid_o = |req_i; assign mask_next = {ppc_out[N-2:0], 1'b0};
  always_ff @(posedge clk or negedge rst_n) begin if (!rst_n) mask <= '0; else if (valid_o && ready_i) mask <= mask_next; else if (valid_o && !ready_i) mask <= ppc_out; end
  if (EnDataPort == 1) begin: gen_datapath always_comb begin data_o = '0; for (int i = 0 ; i < N ; i++) if (winner[i]) data_o = data_i[i]; end end else begin : gen_nodp assign data_o = '1; end
  always_comb begin idx_o = '0; for (int unsigned i = 0 ; i < N ; i++) if (winner[i]) idx_o = i[IdxW-1:0]; end
endmodule
