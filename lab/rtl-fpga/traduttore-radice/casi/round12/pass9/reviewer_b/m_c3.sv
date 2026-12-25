module t(input clk, input rst_n, input [3:0] set, clr, input [3:0][2:0] id, input [2:0] rid, output logic [7:0] busy, output logic hz);
  logic [7:0] nb; always_comb begin nb = busy; for (int i = 0; i < 4; i++) begin if (set[i]) nb[id[i]] = 1'b1; if (clr[i]) nb[id[i] ^ 3'd1] = 1'b0; end hz = nb[rid] & ~busy[rid]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) busy <= '0; else busy <= nb;
endmodule
