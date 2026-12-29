// wide bus: byte enables, aligner, parity, popcount
module s3 #(parameter int W = 2048, localparam int B = W/8, localparam int S = $clog2(B))(input logic clk, rst_n, input logic v, input logic [W-1:0] d, input logic [B-1:0] be, input logic [S-1:0] rot, input logic last,
  output logic [W-1:0] q, output logic [B-1:0] par, output logic [S:0] cnt, output logic [W-1:0] acc);
  logic [W-1:0] r; logic [2*W-1:0] dbl; logic [B-1:0] ber;
  assign dbl = {r, r} >> {rot, 3'b0};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r <= '0; ber <= '0; end else if (v) begin
    for (int i = 0; i < B; i++) if (be[i]) r[i*8 +: 8] <= d[i*8 +: 8];
    ber <= last ? '0 : ber | be;
  end
  always_comb begin cnt = '0; for (int i = 0; i < B; i++) begin par[i] = ^r[8*i +: 8]; cnt += ber[i]; end end
  always_ff @(posedge clk) begin q <= dbl[W-1:0]; for (int i = 0; i < W/32; i++) acc[32*i +: 32] <= acc[32*i +: 32] + (v ? d[32*i +: 32] : 32'd0); end
endmodule
