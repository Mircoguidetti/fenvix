module gclk(input clk, input en = 1'b1, output g); logic l; always_latch if (!clk) l = en; assign g = clk & l; endmodule
module d9(input clk, input en, input [3:0] d, output logic [3:0] q); wire g; gclk u(.clk, .en, .g); always_ff @(posedge g) q <= q + 1; endmodule
