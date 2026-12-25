module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic l; always_latch if (!clk) l = !en;
wire c = clk | l; always_ff @(posedge c) o <= o + 1; initial o = 0; assign o2 = 0;
endmodule
