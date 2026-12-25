module d1(input a, output [31:0] y, output [15:0] z); logic [1:0][3:0] v [2]; assign v = '{default: 4'd5}; typedef struct packed {logic [1:0][3:0] n;} s_t; s_t [1:0] w; assign w = '{default: 4'd5}; assign y = {v[1],v[0],w}; logic [1:0][7:0] k; assign k='{default:4'd5}; assign z=k; endmodule
module d2(input a, b, output [0:3] y); assign y = '{2{a,b}}; endmodule
module d3(input [2:0] s, output y); localparam logic [0:7] LUT = '{1, 0, 0, 1, 0, 1, 0, 0}; assign y = LUT[s]; endmodule
