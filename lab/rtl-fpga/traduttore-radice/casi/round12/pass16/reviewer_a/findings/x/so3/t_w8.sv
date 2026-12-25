module t_w8(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t, u; always_comb begin case (t[1:0]) 0: o = a; 1: o = u; default: o = 3; endcase t = a >> 2; u = ~a; end endmodule
