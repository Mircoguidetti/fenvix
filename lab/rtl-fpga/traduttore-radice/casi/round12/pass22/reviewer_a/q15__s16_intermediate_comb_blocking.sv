// s16 intermediate comb blocking in ff
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic [7:0] t1; always_ff @(posedge clk) begin t1 = a + g; g <= t1 ^ 3; if (t1[0]) h <= t1; end endmodule
