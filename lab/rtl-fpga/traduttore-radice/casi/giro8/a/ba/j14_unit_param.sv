localparam logic [3:0] RV = 4'hA;
module j14_unit_param(input clk, input [3:0] a, output logic [7:0] q); always_ff @(posedge clk) q <= $unit::RV + a + RV; endmodule
