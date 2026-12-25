module t(input clk, input [7:0] d, output logic [7:0] q); wire a = 0; wire b = ~a; logic [7:0] n; initial n = 4; always_comb begin q = d; if (b) q = d + n; end endmodule
