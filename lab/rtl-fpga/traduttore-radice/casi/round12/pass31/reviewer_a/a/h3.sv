// multi-port regfile with bypass, scoreboard, round robin arbiter, lzc, barrel
module t(input clk, rst_n, input [4:0] a1, a2, wa, input [31:0] wd, input we, input [7:0] req, output logic [31:0] r1, r2, output logic [7:0] gnt, output logic [5:0] lz, output logic [31:0] sh, output logic [31:0] busy);
  logic [31:0] rf [32]; logic [2:0] ptr;
  assign r1 = a1 == 0 ? '0 : (we && wa == a1) ? wd : rf[a1]; assign r2 = a2 == 0 ? '0 : (we && wa == a2) ? wd : rf[a2];
  always_ff @(posedge clk) if (we && wa != 0) rf[wa] <= wd;
  always_comb begin gnt = '0; for (int i = 0; i < 8; i++) begin automatic logic [2:0] j = ptr + 3'(i); if (req[j] && gnt == '0) gnt[j] = 1'b1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) ptr <= 0; else foreach (gnt[i]) if (gnt[i]) ptr <= 3'(i + 1);
  always_comb begin lz = 32; for (int i = 0; i < 32; i++) if (r1[i]) lz = 31 - i; end
  always_comb begin sh = r1; for (int i = 0; i < 5; i++) if (r2[i]) sh = r2[5] ? $signed(sh) >>> (1 << i) : sh << (1 << i); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) busy <= '0; else begin if (we) busy[wa] <= 0; if (|gnt) busy[a1] <= 1; end
endmodule
