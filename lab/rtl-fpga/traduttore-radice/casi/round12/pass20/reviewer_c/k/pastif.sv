module t_pastif(input clk, input rst, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk or posedge rst) if (rst) o <= 0; else if ($past(a[0])) o <= $past(a) + 1; endmodule
