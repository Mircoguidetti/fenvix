module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l [2]; logic e; always_comb begin e = en; o = l[1]; end
always_latch if (!e) l[1] = a; always_latch if (f) l[0] = a; assign o2 = l[0];
endmodule
