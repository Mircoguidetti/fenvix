module e9(input logic clk, input logic [3:0] c, d, output logic [3:0] q); logic l; always_latch if (!clk) begin l = 0; if (c[0]|c[1]) l = 1; end always_ff @(negedge l) q <= d; endmodule
