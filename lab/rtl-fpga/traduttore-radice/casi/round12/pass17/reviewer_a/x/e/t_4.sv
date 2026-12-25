module t_4(input clk, input [2:0] p, input [1:0] q, input [7:0] d, output logic [31:0] o); always_ff @(posedge clk) o[(q << 5) + p +: 8] <= d; endmodule
