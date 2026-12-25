module t_bf(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_latch if (!clk) begin for (int i = 0; i < 4; i++) if (a[1:0] == i) m[i] = a; end assign o = m[a[3:2]]; endmodule
