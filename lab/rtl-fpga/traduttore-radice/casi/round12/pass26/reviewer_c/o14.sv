module o14m(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] h; always_ff @(posedge clk) h <= a; assign y = h; endmodule
module o14(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
o14m u[2:0](.clk(clk), .a({a, b, a ^ b}), .y({q, r, s}));
endmodule
