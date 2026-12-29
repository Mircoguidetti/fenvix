interface ii; logic [3:0] s; endinterface
module t(input clk, input [3:0] a, output [3:0] q);
ii n();
reg [3:0] r; always @(posedge clk) r <= n.s + 1; assign q = r;
endmodule
