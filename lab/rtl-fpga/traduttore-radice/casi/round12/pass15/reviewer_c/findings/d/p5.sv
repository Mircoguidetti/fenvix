module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l, k; logic e, h; always_comb begin e = en; h = e & f; o = l; o2 = k; end
always_latch if (h) l = a; always_latch if (!h) k = l;
endmodule
