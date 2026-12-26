module gb1l (input clk, input [7:0] d, output logic [15:0] o, output e1); localparam logic signed [7:0] S = -16; localparam logic [15:0] U = 20;
logic [7:0] m [U + 16'(S / 4)]; always_comb begin foreach (m[i]) m[i] = d; o = m[0]; end assign e1 = $size(m) != 16;
endmodule
