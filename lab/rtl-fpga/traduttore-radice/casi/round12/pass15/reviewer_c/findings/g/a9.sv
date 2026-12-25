module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] q = 8'hff; logic l = 1; always_latch if (en) l = a[0]; wire r = l & q[0]; always_ff @(posedge clk) q <= a; always_ff @(negedge r) o <= o + 1; always_ff @(posedge r) o2 <= o2 + 1;
endmodule
