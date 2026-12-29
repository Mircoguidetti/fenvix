module x_c #(parameter type T = logic)(input clk, input T d, output T o); always_ff @(posedge clk) o <= d; endmodule
module x17(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
x_c #(.T(logic [7:0])) u(.*, .d(a), .o(q)); assign r = 1;
endmodule
