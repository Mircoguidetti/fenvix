module o10(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] m [2][4]; always_ff @(posedge clk) begin foreach (m[i,j]) if (a[2:0] == {i[0], j[1:0]}) m[i][j] <= b; m[0][1:2] <= m[1][0:1]; end assign q = m[a[7]][a[6:5]]; logic [7:0] sum; always_comb begin sum = 0; foreach (m[i]) foreach (m[i][j]) sum += m[i][j]; end assign r = sum; assign s = m[1] == m[0];
endmodule
