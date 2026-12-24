//C clk=2
module c_arroor(input clk, input [3:0] i, input we, input [7:0] d, output reg [7:0] y, output [7:0] z); reg [7:0] m [0:9]; reg [7:0] k [0:2][0:2]; always @(posedge clk) begin if (we) begin m[i] <= d; k[i[3:2]][i[1:0]] <= d; end y <= m[i]; end assign z = k[i[1:0]][i[3:2]]; endmodule
