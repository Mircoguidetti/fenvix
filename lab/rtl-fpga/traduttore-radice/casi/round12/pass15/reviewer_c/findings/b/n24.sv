module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic l = 1; initial l = 1; always_latch if (!clk) l = a[0];
wire k = !l; wire c = !k & !en; always_ff @(negedge c) o <= o + 1; initial o = 0; assign o2 = 0;
endmodule
