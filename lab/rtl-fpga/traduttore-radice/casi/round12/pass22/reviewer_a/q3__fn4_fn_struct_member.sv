// fn4 fn struct member
module t(input [7:0] a, output [7:0] g, h); typedef struct packed {logic signed [3:0] x; logic [3:0] y;} s_t; function automatic s_t f(input [7:0] x); return x; endfunction assign g = f(a).x; assign h = {{4{a[7]}}, a[7:4]}; endmodule
