//C clk=2
module mask_reg(input clk, input [2:0] op, input [63:0] d, output logic [63:0] y); always_ff @(posedge clk) y <= d & {32{op == 3'd2}}; endmodule
