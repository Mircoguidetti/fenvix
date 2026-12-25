module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v = 1; always_latch if (en) v = f; wire w = v; logic l; always_latch if (!w) l = 1; assign o = {8{l}}; assign o2 = 0;
endmodule
