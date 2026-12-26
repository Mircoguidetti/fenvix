module c5(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
logic [15:0] q; always_comb begin unique case (u + 16'(s >>> 2)) 16'd5: q = 0; 16'd700: q = 1; default: q = u + 16'(s >>> 2); endcase end assign e1 = q != (g == 5 ? 0 : g == 700 ? 1 : g); logic [31:0] v; always_comb begin v = 0; v[n +: 16] = u + 16'(s >>> 2); end assign e2 = v != ({16'd0, g} << n); assign e3 = (n[0] ? u + 16'(s >>> 2) : u - 16'(s >>> 2)) != (n[0] ? g : 16'(u - t)); assign e4 = !(u + 16'(s >>> 2)) != (g == 0); wire [15:0] y; assign y = (u + 16'(s >>> 2)) >> n; assign e5 = y != (g >> n); assign o = 0;
endmodule
