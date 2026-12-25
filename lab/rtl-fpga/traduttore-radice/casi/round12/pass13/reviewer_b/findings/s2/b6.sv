module b6(input clk, input [7:0] a, input [2:0] s, output logic [7:0] q, output logic f); logic [7:0] v; 
 always_comb begin v = a; for (int i = 0; i < 8; i++) begin if (v[i]) break; v[i] = 1; end end
 always_ff @(posedge clk) q <= v; always_comb begin f = 0; for (int i = 7; i >= 0; i--) if (i <= s && a[i]) f = ~f; end endmodule
