module t(input clk, input [7:0] s, k, z, input [7:0] d, e, output logic [7:0] q); always_comb begin q = d ^ e; if (s==200) q = q + 1; if (k==77) q = q << 1; if (z==13) q = ~q; end endmodule
