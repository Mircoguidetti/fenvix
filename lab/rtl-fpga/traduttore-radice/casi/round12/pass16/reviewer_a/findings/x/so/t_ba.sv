module t_ba(input clk, input [7:0] a, output logic [7:0] o); struct packed {logic [3:0] h, l;} s; always_comb begin s.h = a[3:0]; s.l = s.h + 1; end assign o = s; endmodule
