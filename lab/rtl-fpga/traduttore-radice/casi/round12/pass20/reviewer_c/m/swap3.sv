module t_swap3(input clk, input [7:0] a, output logic [15:0] o); logic [7:0] m [2]; always_ff @(posedge clk) begin m = '{m[1], m[0] ^ a}; end assign o = {m[0], m[1]}; endmodule
