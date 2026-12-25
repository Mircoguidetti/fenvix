module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l; logic e, k; always_comb begin e = en; k = l[0] ^ f; end logic [7:0] m;
always_latch if (!e) l = a; always_latch if (k) m = a; assign o = m; assign o2 = l;
endmodule
