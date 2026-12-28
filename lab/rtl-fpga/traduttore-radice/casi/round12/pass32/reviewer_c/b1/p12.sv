module t(input clk, input en, input [3:0] d, output logic [7:0] o); logic [3:0] w [2]; initial begin w[1] = 4'hd; end always_comb w[0] = d; assign o = {w[1], w[0]}; endmodule
