module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic w; assign w = en; logic [1:0] l = 2'b11; always_latch if (!clk) l = {en, w};
always_ff @(negedge l[1]) o <= a + 3; always_ff @(posedge l[0]) o2 <= o2 + 1;
endmodule
