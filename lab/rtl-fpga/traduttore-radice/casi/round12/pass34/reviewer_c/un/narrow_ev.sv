module ss(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
wire [3:0] k; ss u(.i(a), .o(k[1:0]));
reg [3:0] r=0; always @(posedge clk) if ((k) == 0) r <= r + 1; assign q = r;
endmodule
