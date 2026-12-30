module t24(input logic clk, input logic [7:0] sel, input logic [255:0][15:0] d, output logic [15:0] y); always_ff @(posedge clk) y <= d[sel]; endmodule
