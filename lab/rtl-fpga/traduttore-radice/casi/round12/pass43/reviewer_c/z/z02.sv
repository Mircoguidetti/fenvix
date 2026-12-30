module z02(input clk, input [7:0] a, b, output reg [15:0] y, output reg [8:0] z, output [7:0] w, output lt); // context-determined widths
 always @(posedge clk) begin y <= (a + b) >> 1; z <= {a + b} >> 1; end assign w = (a + b + 9'd1) >> 1; assign lt = (a - b) > 0 && ~a[0] == 1'b1 && (~a == 8'h0 | -b < 8'd9); endmodule
