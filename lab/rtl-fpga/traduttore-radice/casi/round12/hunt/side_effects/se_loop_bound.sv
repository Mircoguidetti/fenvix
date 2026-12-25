module se_loop_bound(input clk, input [2:0] a, output logic [7:0] n);
  always_comb begin automatic int e = a; n = 0; for (int i = 0; i < 8; i++) begin if (i >= e) break; if (i == 2) continue; e = e - (i & 1); n = n + 8'(i) + 1; end end
endmodule
