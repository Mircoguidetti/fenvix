//C clk=2
module b_nbamix(input clk, input [7:0] d, input [2:0] i, input [2:0] j, output reg [7:0] q, output reg [7:0] r, output reg [7:0] t);
 always @(posedge clk) begin q <= d; q[i] <= ~d[i]; q[j +: 2] <= 2'b10; {r[7:4], t[3:0]} <= {r[3:0], d[7:4]}; {t[4 + i[1:0]], r[j[1:0]]} <= d[1:0]; end endmodule
