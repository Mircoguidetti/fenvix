module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l; logic e; always_comb begin e = en; o = l; end
logic lc; always_latch if (!clk) lc = e; wire g = clk & lc; always_ff @(posedge g) l <= a; assign o2 = 0;
endmodule
