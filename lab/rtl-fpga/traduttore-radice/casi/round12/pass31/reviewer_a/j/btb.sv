module btb(input clk, rst, input [31:0] pc, input upd, input [31:0] upc, utgt, input taken, output logic pred, output logic [31:0] npc);
  logic [23:0] tag [64]; logic [31:0] tgt [64]; logic [1:0] ctr [64];
  wire [5:0] i = pc[7:2]; wire [5:0] u = upc[7:2]; wire m = tag[u] == upc[31:8];
  assign pred = tag[i] == pc[31:8] && ctr[i] >= 2; assign npc = pred ? tgt[i] : pc + 4;
  always_ff @(posedge clk) if (upd) begin
    if (m) begin if (taken) ctr[u] <= ctr[u] == 3 ? 3 : ctr[u] + 1; else ctr[u] <= ctr[u] == 0 ? 0 : ctr[u] - 1; end
    else if (taken) begin tag[u] <= upc[31:8]; ctr[u] <= 2; end
    if (taken) tgt[u] <= utgt; end
endmodule
