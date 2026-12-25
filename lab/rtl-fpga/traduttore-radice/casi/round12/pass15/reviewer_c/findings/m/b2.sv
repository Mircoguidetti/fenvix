module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] v = 200; always_comb v = a; wire w = v > 100; logic l; always_latch if (w) l = 1; assign o = {8{l}}; assign o2 = 0;
endmodule
