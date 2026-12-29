module t(input logic clk, input logic [7:0] a, input logic [5:0] sel, output logic y); logic [63:0] v; always_ff @(posedge clk) v <= {v, a}; assign y = v[63 - sel]; endmodule
