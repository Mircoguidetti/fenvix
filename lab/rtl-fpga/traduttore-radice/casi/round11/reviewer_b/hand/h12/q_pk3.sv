//C clk=2
module q_pk3(input clk, input [1:0] i, input [1:0] j, input [3:0] d, output logic [3:0] q, output logic [35:0] all); logic [2:0][2:0][3:0] p; always_ff @(posedge clk) p[i][j] <= d; assign q = p[j][i]; assign all = p; endmodule
