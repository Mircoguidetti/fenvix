module t_del2(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] #2 w = a + 1; always @(posedge clk) o <= w; endmodule
