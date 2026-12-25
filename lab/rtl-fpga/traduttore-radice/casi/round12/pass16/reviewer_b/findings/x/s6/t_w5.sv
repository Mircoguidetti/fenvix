module t_w5(input [7:0] g, output logic [7:0] y); task automatic rv(input logic [7:0] a, output logic [7:0] b); for (int i = 0; i < 8; i++) b[7-i] = a[i]; endtask always_comb rv(g, y); endmodule
