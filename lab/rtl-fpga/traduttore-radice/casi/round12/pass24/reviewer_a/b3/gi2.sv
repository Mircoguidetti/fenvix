module gi2 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
assign o = d; suba #(.P(U + 16'(S >>> 2))) s(e1); endmodule module suba #(parameter logic [15:0] P = 1)(output e); assign e = P != 16;
endmodule
