module t(input [15:0] a, input signed [7:0] s, input [3:0] i, output y, z, w, output [31:0] v, u, output y2);
 assign y = int'(a) < int'(16'(i) + 16'(s >>> 2));
 assign z = 32'(a) < int'(16'(i) + 16'(s >>> 2));
 assign v = int'(16'(i) + 16'(s >>> 2));
 assign u = 32'(16'(i) + 16'(s >>> 2));
 wire signed [7:0] q = s >>> 2; wire [15:0] r = i + {{8{q[7]}},q};
 assign w = a < r;
 assign y2 = int'(a) < int'(r);
endmodule
