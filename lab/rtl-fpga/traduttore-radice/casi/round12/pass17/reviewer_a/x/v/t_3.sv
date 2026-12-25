module t_3(input clk, input [7:0] a, output logic [7:0] o); wire rst = 1; always_ff @(posedge clk or posedge rst) if (rst) o <= 5; else o <= a; endmodule
