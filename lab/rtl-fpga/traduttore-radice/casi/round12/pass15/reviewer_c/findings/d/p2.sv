module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l; logic [1:0] e; always_comb begin e[0] = en; e[1] = l[0]; end
always_latch if (!e[0]) l = a; assign o = l; assign o2 = e[1];
endmodule
