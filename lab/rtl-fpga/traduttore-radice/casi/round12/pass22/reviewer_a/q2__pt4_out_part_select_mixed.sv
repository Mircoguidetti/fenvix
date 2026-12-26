// pt4 out part select mixed
module sub(input [7:0] p, output [7:0] o); assign o = p; endmodule
module t(input [7:0] a, output [7:0] g, h); wire [3:0] x, y; sub u(a, {x, y}); assign g = {y, x}; assign h = {a[3:0], a[7:4]}; endmodule
