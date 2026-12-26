// sm1 streams
module t(input [15:0] a, output [15:0] g, h, g1, h1, g2, h2); assign g = {<<4{a}}; assign h = {a[3:0],a[7:4],a[11:8],a[15:12]}; assign g1 = {<<3{a[8:0]}} ; assign h1 = {a[2:0],a[5:3],a[8:6],7'b0}; assign g2 = {<<5{a}}; assign h2 = {a[4:0],a[9:5],a[14:10],a[15]}; endmodule
