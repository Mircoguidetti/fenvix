module os_bound(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(posedge clk) n <= n + a; endmodule
module os_leaf(input clk, input [7:0] a, output [7:0] q); wire [7:0] n; assign q = n ^ a; endmodule
bind os_leaf os_bound b(.*);
module os_bind(input clk, input [7:0] a, output [7:0] q); os_leaf u(.*); endmodule
