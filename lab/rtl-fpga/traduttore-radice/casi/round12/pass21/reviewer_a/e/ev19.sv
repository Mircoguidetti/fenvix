module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
wire [7:0] w; assign #0 w=a; always @(w or b) begin g=w; h=b; end
endmodule
