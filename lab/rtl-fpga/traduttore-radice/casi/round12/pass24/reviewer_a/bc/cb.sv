module cb(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
typedef struct packed {logic [15:0] addr; logic v;} r_t; r_t r; assign r = '{16'(u + 16'(s >>> 2)), n[0]}; assign e1 = r.addr != g; r_t q; always_comb begin q.addr = u + 16'(s >>> 2); q.v = 0; end assign e2 = q.addr != g; r_t w; always_comb w = '{addr: u - 16'(s >>> 1), default: '0}; wire signed [15:0] t1 = s >>> 1; assign e3 = w.addr != 16'(u - t1); assign e4 = (ub inside {[16'd9 : u + 16'(s >>> 2)]}) != (ub >= 9 && ub <= g); assign e5 = (ub inside {[u + 16'(s >>> 2) : 16'hfff0]}) != (ub >= g && ub <= 16'hfff0); assign o = g;
endmodule
