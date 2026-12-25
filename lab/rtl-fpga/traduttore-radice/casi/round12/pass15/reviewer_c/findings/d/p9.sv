module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l; logic e; always_comb begin e = en; o = l; end always_latch begin if (e) begin if (f) l[3:0] = a[3:0]; end end always_comb o2 = l; assign l[7:4] = 0;
endmodule
