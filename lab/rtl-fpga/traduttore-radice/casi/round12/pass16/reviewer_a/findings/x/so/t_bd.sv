module t_bd(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin case (a[1:0]) 0: t = 1; 1: t = 2; 2: t = 3; 3: t = 4; endcase o = t + 1; end endmodule
