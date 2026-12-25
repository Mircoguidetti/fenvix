module e1(input clk, input [7:0] a, input [31:0] b, output logic [7:0] y, output logic [31:0] z, output [31:0] w);
 always_ff @(posedge clk) begin y <= a/a; z <= b / b; end
 wire [31:0] c = b; assign w = c / c;
endmodule
