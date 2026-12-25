module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] l [2]; logic e; logic [7:0] r; always_comb begin e = en; r = l[f]; end always_latch if (!e) l[a[0]] = a; assign o = r; assign o2 = 0;
endmodule
