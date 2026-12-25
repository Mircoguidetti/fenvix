module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic l; logic nc, g; always_comb begin nc = ~clk; g = clk & l; end always_latch if (nc) l = en; always_ff @(posedge clk) o <= {8{g}}; assign o2 = 0;
endmodule
