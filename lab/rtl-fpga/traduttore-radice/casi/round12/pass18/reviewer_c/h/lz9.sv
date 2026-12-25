module t(input clk, input [7:0] a, output logic [7:0] o, p); logic [15:0] m; always_comb m = {8'hff, a}; wire [4:0] n = 12; assign o = m[n +: 8] + 1; assign p = m[n +: 8] ^ a; endmodule
