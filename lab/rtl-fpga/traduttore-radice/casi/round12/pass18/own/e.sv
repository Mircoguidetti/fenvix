module e1(input a, output [15:0] y, output [15:0] z); typedef struct packed {logic [3:0] p, q;} s_t; s_t v [2]; assign v = '{default: 4'd5}; assign y = {v[1],v[0]}; 
typedef struct packed {s_t m, n;} u_t; u_t w; assign w = '{default: 4'd5}; assign z=w; endmodule
module e2(input a, output [15:0] y, output [15:0] z); typedef struct packed {logic [3:0] p, q;} s_t; s_t [1:0] v; assign v = '{default: 4'd5}; assign y = v; 
typedef struct {logic [7:0] m[2];} u_t; u_t w; assign w = '{default: 4'd5}; assign z={w.m[0],w.m[1]}; endmodule
module e3(input a, output [15:0] y, output [15:0] z);typedef struct packed {logic [3:0] p, q;} s_t; s_t [1:0] v; assign v = '{'{default: 4'd5}, '{default:4'd2}}; assign y = v; logic [3:0][3:0] g; assign g = '{default: 4'd5}; assign z = g; endmodule
