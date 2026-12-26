module ge4 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; logic [7:0] m [V + P ** 2]; always_comb begin foreach (m[i]) m[i] = d; o = m[0]; end assign e1 = $size(m) != 189;
endmodule
