module leaf(input [7:0] a, output [7:0] o, output ok); assign o = a + 1; assign ok = a[0]; endmodule
module md7(input clk, input [7:0] a, output logic [7:0] y, output logic z);
 wire [7:0] o; wire ok; assign ok = 1'b1; leaf u(a, o, ok);
 always_ff @(posedge clk) begin y <= o; z <= ok; end
endmodule
