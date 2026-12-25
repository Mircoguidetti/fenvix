module icg(input clk, en, output g); logic l = 1; always_latch if (!clk) l = en; assign g = !clk & l; endmodule
module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
wire g; icg u(clk, en, g); always_ff @(negedge g) o <= o + 1; assign o2 = 0;
endmodule
