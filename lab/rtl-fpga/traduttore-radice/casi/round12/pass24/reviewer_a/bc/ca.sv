module ca(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
typedef struct packed {logic [15:0] addr; logic v;} r_t; r_t r, r2; always_ff @(posedge clk) begin r <= '{addr: u + 16'(s >>> 2), v: n[0]}; r2 <= {g, n[0]}; end assign e1 = r != r2; assign {e2,e3,e4,e5} = 0; assign o = r.addr;
endmodule
