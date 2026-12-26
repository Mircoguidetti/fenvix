module t_swap5(input clk, input [7:0] a, input s, output logic [15:0] o); logic [7:0] m [2]; always_comb begin m[0] = a; m[1] = ~a; m = s ? '{m[1], m[0]} : m; end assign o = {m[0], m[1]}; endmodule
