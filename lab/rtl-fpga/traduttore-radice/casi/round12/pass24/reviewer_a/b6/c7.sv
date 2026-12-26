module c7 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; always_comb begin o = 0; for (int i = 0; i < V + P ** 2; i++) o = o + 1; end assign e1 = o != 189;
endmodule
