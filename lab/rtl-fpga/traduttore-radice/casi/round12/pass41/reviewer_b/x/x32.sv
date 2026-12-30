module x32(input logic clk, input logic [7:0] a, output logic [7:0] y); logic [7:0] m [2][2][2]; always_ff @(posedge clk) begin m[a[0]][a[1]] <= '{a, y}; m[1][0][1] <= m[a[2]][a[3]][a[4]]; end assign y = m[a[5]][a[6]][a[7]];
endmodule
