module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l; logic e, e2; always_comb begin e = en; o = l; end always_comb e2 = e & f;
always_latch if (!e2) l = a; assign o2 = 0;
endmodule
