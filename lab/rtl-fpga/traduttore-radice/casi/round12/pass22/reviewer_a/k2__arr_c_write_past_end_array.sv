// arr_c write past end array
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic [7:0] v [3]; v = '{0, 0, 0}; v[x[1:0]] = 5; return {v[0], v[1], v[2]}; endfunction localparam logic [31:0] P = f(3); assign g = P; assign h = 0; endmodule
