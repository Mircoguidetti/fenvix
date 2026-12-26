module gh8 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
logic [7:0] m [U + 16'(S / 4)]; always_comb begin foreach (m[i]) m[i] = d; o = m[0]; end wire [31:0] z = $size(m); assign e1 = z != 16;
endmodule
