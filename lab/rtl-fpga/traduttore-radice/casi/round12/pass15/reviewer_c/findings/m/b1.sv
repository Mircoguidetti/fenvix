module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v = 1; always_comb v = en; wire w = v & 1'b1; int c; always @(w) c = c + 1; assign o = c[7:0]; assign o2 = 0;
endmodule
