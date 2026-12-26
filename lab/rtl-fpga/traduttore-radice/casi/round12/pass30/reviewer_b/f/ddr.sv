// t - clk=2
module t(input clk, input [7:0] d, output [7:0] o, output reg [7:0] rp, rn); reg [7:0] hi,lo; always @(posedge clk) hi<=d; always @(negedge clk) lo<=hi; assign o=clk?hi:lo; always @(posedge clk) rn<=lo; always @(negedge clk) rp<=o; endmodule
