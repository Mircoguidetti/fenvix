module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] m[16]; for (genvar i=0;i<16;i++) begin logic g; always_latch if (!clk) g = we && a==i; always_latch if (clk & g) m[i] = d; end assign q = m[b], r = m[a];
endmodule
