// t - clk=2
module t(input clk, input [3:0] i, input [7:0] d, output logic [3:0][7:0] y, output logic o); logic [15:0][7:0] m; always_ff @(posedge clk) begin m[i]<=d; m[i][i[2:0]]<=1; m[15:12]<={d,m[15:13]}; end assign y=m[{i[3:2],2'd0}+:4]; assign o=^m[i[3:1]*2+:2]; endmodule
