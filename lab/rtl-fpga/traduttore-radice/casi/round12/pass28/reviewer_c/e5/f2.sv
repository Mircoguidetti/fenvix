

module f2(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [3:0] m [2][3]; always_ff @(posedge clk) if (n == 7) m <= '{default: '0}; else if (n == 6) m <= '{'{1, 2, 3}, '{default: 4'd9}}; else m[n[0]][n[2:1]] <= a; assign o = {m[0][0], m[0][2], m[1][1], m[1][0]}; endmodule














