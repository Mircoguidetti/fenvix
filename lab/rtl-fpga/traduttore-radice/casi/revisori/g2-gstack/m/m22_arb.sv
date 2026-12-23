module q(input logic clk, input logic rst_n, input logic [3:0] req, input logic g, output logic [1:0] idx);
  logic [1:0] rr_q; logic [3:0] upper;
  for (genvar i = 0; i < 4; i++) begin : gen_mask
    if (i == 0) begin : gf assign upper[i] = 1'b0; end else begin : go assign upper[i] = (2'(i) > rr_q) ? req[i] : 1'b0; end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rr_q <= '0; else if (g) rr_q <= upper[1] ? 1 : upper[2] ? 2 : 3;
  assign idx = rr_q;
endmodule
