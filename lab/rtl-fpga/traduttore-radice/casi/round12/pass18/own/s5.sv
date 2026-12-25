module s5(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output logic [15:0] o); always_ff @(posedge clk) o[$signed(a[5:2])] <= b[0]; endmodule
