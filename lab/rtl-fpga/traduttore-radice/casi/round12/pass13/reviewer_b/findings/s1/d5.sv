module d5(input clk, input [2:0] i, input [3:0] d, output logic [31:0] m, output logic [15:0] n); always_ff @(posedge clk) begin m[(i+1)*4 +: 4] <= d; n[8*i -: 2] <= d[1:0]; end endmodule
