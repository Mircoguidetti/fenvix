interface ii; logic [3:0] s; modport m(input s); endinterface
module ss(ii.m p, output [3:0] o); assign o = p.s; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
ii n(); wire [3:0] k; ss u(n, k);
reg [3:0] r=0; always @(posedge clk) if ((k) == 0) r <= r + 1; assign q = r;
endmodule
