module c(input [7:0] a, output [7:0] y); assign y = ~a; endmodule
module c22_port_width_trunc(input clk, input signed [3:0] a, output reg [11:0] q); wire [3:0] n; wire [11:0] m; c u(a, n); c v({4'd3, a, a}, m); always @(posedge clk) q <= {n} ^ m;
endmodule
