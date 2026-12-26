// tp1 type param
module sub #(type T = logic [3:0], parameter T V = '1)(input [7:0] a, output [15:0] o); T x; assign x = a; assign o = {8'(V), 8'(x)}; endmodule
module t(input [7:0] a, output [15:0] g, h, g1, h1); sub #(.T(logic signed [4:0])) u(a, g); assign h = {8'hff, {3{a[4]}}, a[4:0]}; sub v(a, g1); assign h1 = {8'h0f, 4'b0, a[3:0]}; endmodule
