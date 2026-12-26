module inv #(parameter ACTIVE_LOW = 1)(input rst, output r); assign r = ~ACTIVE_LOW ? rst : !rst; endmodule
module t_e2 #(parameter bit ACTIVE_LOW = 1)(input clk, input rst, input [3:0] a, output logic [3:0] o); wire r; inv #(.ACTIVE_LOW(ACTIVE_LOW)) u(rst, r); always_ff @(posedge clk) if (r) o <= 0; else o <= a; endmodule
