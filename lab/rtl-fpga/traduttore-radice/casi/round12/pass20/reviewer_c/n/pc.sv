module t_pc(input clk, input rst, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk or posedge rst) if (rst) o <= 0; else if ($changed(a)) o <= o + 1; endmodule
