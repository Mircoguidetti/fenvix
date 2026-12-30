module n1(input clk, input \d[0] , d_0_, output reg \y[0] , y_0_); always @(posedge clk) begin \y[0] <= \d[0] ; y_0_ <= ~d_0_; end endmodule
module n2(input clk, input [1:0] d, input \d[0] , output reg [1:0] y, output reg \y[0] ); always @(posedge clk) begin \y[0] <= \d[0] ; y <= ~d; end endmodule
module n3(input clk, input [1:0] d, input \d[0] , output reg [1:0] y [2], output reg [1:0] \y[0] ); always @(posedge clk) begin \y[0] <= {2{\d[0] }} ; y[0] <= ~d; y[1] <= d; end endmodule
module n4(input clk, input \a.b , \a.c , output reg \y.z , output \y.w ); wire [1:0] a; assign a = {\a.b , \a.c }; always @(posedge clk) \y.z <= ^a; assign \y.w = \y.z ^ \a.b ; endmodule
module n5(input clk, input [3:0] \d[0] , \d[1] , output reg [3:0] \y[0] , \y[1] ); always @(posedge clk) begin \y[0] <= \d[0] - \d[1] ; \y[1] <= \d[1] ; end endmodule
