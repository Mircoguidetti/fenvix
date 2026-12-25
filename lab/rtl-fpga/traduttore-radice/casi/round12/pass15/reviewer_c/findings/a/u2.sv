module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m; integer k; always_comb begin for (k = 0; k < 8; k = k + 1) m[k] = a[7-k]; end assign o = m; assign o2 = 0;
endmodule
