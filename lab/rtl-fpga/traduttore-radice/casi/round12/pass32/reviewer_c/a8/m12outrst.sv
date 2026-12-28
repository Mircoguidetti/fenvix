module g(input clk, output logic q); always_ff @(posedge clk) q <= 1; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o); logic rn; initial rn = 1'b0; g u(.clk, .q(rn)); always_ff @(posedge clk or negedge rn) if (!rn) o <= 5; else o <= d; endmodule
