module t_b9(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] s [3]; always_comb begin s[0] = a; for (int i = 1; i < 3; i++) s[i] = s[i-1] << 1; end assign o = s[2]; endmodule
