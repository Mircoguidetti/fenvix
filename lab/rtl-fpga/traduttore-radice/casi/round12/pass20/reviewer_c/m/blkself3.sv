module t_blkself3(input clk, input [7:0] a, output logic [31:0] o); logic [3:0][7:0] m; always_ff @(posedge clk) begin m[3:1] = m[2:0]; m[0] = a; end assign o = m; endmodule
