// st4 array pattern ctx signed
module t(input signed [7:0] a, b, output [31:0] g, h); logic [15:0] u [2]; assign u = '{a, a * b}; assign g = {u[0], u[1]}; assign h = {{8{a[7]}}, a, 16'({{8{a[7]}}, a} * {{8{b[7]}}, b})}; endmodule
