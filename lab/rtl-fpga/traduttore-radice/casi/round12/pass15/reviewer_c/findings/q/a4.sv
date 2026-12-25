module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic l; logic e, g; always_comb begin e = en; g = clk & l; end always_latch if (!clk) l = e; always_ff @(posedge g) o <= a; assign o2 = 0;
endmodule
