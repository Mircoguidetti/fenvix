module ro4(input clk, input [7:0] v, output logic [7:0] o1); wire [7:0] k0 = 0; wire signed [31:0] mi = 32'sh80000000, m1 = -1; wire z = 0;  assign o1 = ((8'(k0 ** -1)) * 8'd0) + 8'd1; endmodule
