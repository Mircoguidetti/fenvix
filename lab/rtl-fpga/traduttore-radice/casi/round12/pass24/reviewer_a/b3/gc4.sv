module gc4(input clk, input signed [7:0] s, input [15:0] u, input [7:0] d, output logic [31:0] o, output e1, e2, e3, e4, e5);
logic signed [15:0] t; assign t = s >>> 2;
assign e1 = (u + 16'(s >>> 2)) != u + t; 
logic [15:0] x; always_comb begin x = u; x += 16'(s >>> 2); end assign e2 = x != u + t;
logic [15:0] m [2]; always_comb begin m[0] = u; m[1] = u; m[s[0]] = m[s[0]] + 16'(s >>> 2); end assign e3 = m[s[0]] != u + t;
function automatic [15:0] f(input [15:0] a); return a; endfunction assign e4 = f(u + 16'(s >>> 2)) != u + t;
sub4 #(16) q(u + 16'(s >>> 2), u + t, e5);
assign o = d;
endmodule
module sub4 #(parameter W = 1)(input [W-1:0] a, b, output e); assign e = a != b; endmodule
