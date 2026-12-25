module sb(input clk, input en, output reg z); reg dw = 0; always @(posedge clk) dw = ~dw; always @(posedge dw) z = $sampled(en); endmodule
module n1(input clk, output z); sb b(.clk(clk),.en(1'h1),.z(z)); endmodule
module sc(input clk, input en, output reg z); reg dw = 0; always @(posedge clk) dw = ~dw; wire t = en; always @(posedge dw) z = $sampled(t); endmodule
module n2(input clk, output z); sc b(.clk(clk),.en(1'h1),.z(z)); endmodule
module n3(input clk, output reg z); wire t = 1; always @(posedge clk) z <= $sampled(t); endmodule
module n4(input clk, output reg z); wire t; assign t = 1; wire u = t; always @(posedge clk) z <= $sampled(u); endmodule
module sd(input clk, input en, output reg z); always @(posedge clk) z <= $sampled(en); endmodule
module n5(input clk, output z); sd b(.clk(clk),.en(1'h1),.z(z)); endmodule
module n6(input clk, output z); sb b(.clk(clk),.en(1'h1),.z(z)); sb c(.clk(clk),.en(1'h0),.z()); endmodule
module se(input clk, input en, output reg z, output p); reg dw = 0; always @(posedge clk) dw = ~dw; wire s = en; wire a, b; assign b = s | a; assign a = 0 & b; always @(posedge dw) z = $sampled(b); assign p = b; endmodule
module n7(input clk, output z, p); se b(.clk(clk),.en(1'h1),.z(z),.p(p)); endmodule
module n8(input clk, input a, output z); sb b(.clk(clk),.en(a),.z(z)); endmodule
module sf(input clk, input en, output reg z); reg dw = 0; always @(posedge clk) dw = ~dw; always @(posedge dw) z = en; endmodule
module n9(input clk, output z); sf b(.clk(clk),.en(1'h1),.z(z)); endmodule
