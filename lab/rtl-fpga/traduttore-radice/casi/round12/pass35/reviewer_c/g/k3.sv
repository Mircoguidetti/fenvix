module t(input clk, input [3:0] a, output logic [3:0] y); class C; int x; endclass always @(posedge clk) y <= a; endmodule
