module f15(input clk, input [7:0] a, b, output logic [7:0] y); logic [7:0] x [2][3]; always_ff @(posedge clk) begin x[0] <= '{a,b,8'd1}; x[1] <= x[0]; y <= x[1][a[0]] ^ x[1][2]; end endmodule
