module v1(input clk, output reg z); wire en; assign en = 1'b1; reg dw = 0; always @(posedge clk) dw = ~dw; always @(posedge dw) z = $sampled(en); endmodule
module v2(input clk, output reg z); wire en; assign en = 1'b1; reg dw = 0; always @(posedge clk) dw <= ~dw; always @(posedge dw) z <= $sampled(en); endmodule
module v3(input clk, input a, output reg z); wire en; assign en = a; reg dw = 0; always @(posedge clk) dw = ~dw; always @(posedge dw) z = $sampled(en); endmodule
module v4(input clk, output reg z); wire en; assign en = 1'b1; reg dw = 0; always @(posedge clk) dw = ~dw; always @(posedge dw) z = en; endmodule
