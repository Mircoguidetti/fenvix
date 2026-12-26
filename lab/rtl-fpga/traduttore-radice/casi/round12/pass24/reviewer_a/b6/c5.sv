module c5 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; sub #(.W(V + P ** 2)) u(e1); assign o = 0; endmodule module sub #(parameter int W = 1)(output e); assign e = W != 189;
endmodule
