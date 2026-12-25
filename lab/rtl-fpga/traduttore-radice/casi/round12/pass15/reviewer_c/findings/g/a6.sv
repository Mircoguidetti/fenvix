module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic q = 1; always_ff @(posedge clk) q <= en; logic l; always_latch if (clk) l = q; wire r = ~l & q; always_ff @(negedge r) o <= o + 1; always_ff @(posedge r) o2 <= o2 + 1;
endmodule
