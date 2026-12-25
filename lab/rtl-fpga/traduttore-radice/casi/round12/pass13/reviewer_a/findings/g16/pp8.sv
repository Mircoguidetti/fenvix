module pp8_u(input t, output logic k); always @(posedge t) k = 1; endmodule
module pp8(input clk, input [7:0] a, output logic [7:0] y); wire k; pp8_u u(1'b1, k); always @(posedge clk) y <= k + a; endmodule
