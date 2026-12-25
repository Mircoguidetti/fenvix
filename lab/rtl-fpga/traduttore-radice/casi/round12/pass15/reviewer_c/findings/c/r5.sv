module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic l = 1; always_latch if (!clk) l = en; wire g = ~clk & l;
always_ff @(negedge g) o <= o + 1; assign o2 = 0;
endmodule
