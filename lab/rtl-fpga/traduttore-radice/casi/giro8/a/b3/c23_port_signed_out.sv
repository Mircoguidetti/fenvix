module c(input signed [3:0] a, output signed [3:0] y); assign y = -a; endmodule
module c23_port_signed_out(input clk, input signed [3:0] a, output reg [11:0] q); wire signed [3:0] n; c u(a, n); always @(posedge clk) q <= n;
endmodule
