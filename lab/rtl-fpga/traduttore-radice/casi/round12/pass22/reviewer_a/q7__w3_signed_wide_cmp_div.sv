// w3 signed wide cmp div
module t(input signed [79:0] a, b, output g, h, output [79:0] g1, h1, g2, h2); assign g = a < b; assign h = {~a[79], a[78:0]} < {~b[79], b[78:0]}; wire [79:0] ma = a[79] ? -a : a, mb = b[79] ? -b : b; assign g1 = a / b; assign h1 = b == 0 ? 0 : a[79] ^ b[79] ? -(ma / mb) : ma / mb; assign g2 = a % b; assign h2 = b == 0 ? 0 : a[79] ? -(ma % mb) : ma % mb; endmodule
