
module q3(input clk, input [7:0] a, input [3:0] c, output logic [7:0] o); wire [7:0] n = 0; always_ff @(posedge clk iff (n / n) == 0) o <= a; endmodule
