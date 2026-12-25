module t_xorinit(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] s = 8'hFF, t = s; always_ff @(posedge clk) begin s <= s ^ a; t <= t + s; end assign y = t; endmodule
