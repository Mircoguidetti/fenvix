module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; always_ff @(posedge clk) begin m[p+1][3:0] <= d[3:0]; m[p][7:4] <= d[7:4]; end assign o=m[p]; endmodule
