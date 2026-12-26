module c6(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
logic sq; always_ff @(posedge clk) sq <= ($past(u + 16'(s >>> 2)) == 16'd0); logic [15:0] pg; always_ff @(posedge clk) pg <= g; logic z; always_ff @(posedge clk) z <= pg == 0; assign e1 = sq != z; logic f1, f2; always_ff @(posedge clk) begin f1 <= $stable(u + 16'(s >>> 2)); f2 <= g == pg; end assign e2 = f1 != f2; always_comb assert (1); assign {e3,e4,e5} = 0; assign o = 0;
endmodule
