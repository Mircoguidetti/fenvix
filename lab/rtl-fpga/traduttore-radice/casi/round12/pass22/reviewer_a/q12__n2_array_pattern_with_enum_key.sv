// n2 array pattern with enum keys
module t(input [7:0] a, output [15:0] g, h); typedef enum logic {R, S} e; logic [7:0] v [2]; assign v = '{S: a, R: 8'h11}; assign g = {v[0], v[1]}; assign h = {8'h11, a}; endmodule
