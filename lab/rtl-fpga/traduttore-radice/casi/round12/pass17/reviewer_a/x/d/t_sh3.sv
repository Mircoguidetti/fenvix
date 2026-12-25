module t_sh3(input clk, input [1:0] bank, input [2:0] col, input [2:0] off, input d, output logic [15:0] o); always_ff @(posedge clk) o[(bank << 4) + col + off] <= d; endmodule
