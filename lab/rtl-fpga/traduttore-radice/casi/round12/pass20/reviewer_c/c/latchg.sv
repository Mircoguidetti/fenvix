module icg(input clk, en, output g); logic l; always_latch if (!clk) l = en; assign g = clk & l; endmodule
module t_latchg(input clk, input en, input [7:0] a, output logic [7:0] o); wire g; icg u(clk, en, g); always_ff @(posedge g) o <= o + a; endmodule
