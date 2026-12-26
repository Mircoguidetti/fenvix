module c1 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; for (genvar i = 0; i < 4; i++) begin : g localparam logic signed [3:0] Q = 1 - i; wire [V + Q ** 2 - 1:0] w = '1; if (i == 3) assign e1 = $bits(w) != 20 + 14 * 14; end assign o = 0;
endmodule
