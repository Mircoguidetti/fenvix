module s05(input [3:0] a, b, input c, output [3:0] x, y, z, output s, t, output [3:0] v);
 and g [3:0] (x, a, b); xnor h (s, a[0], b[1], c); nor (t, a[1], b[2]); wire [3:0] k; supply1 one; supply0 nul;
 bufif1 q [3:0] (y, a, c); notif0 r [3:0] (y, b, c); buf (z[0], z[1], a[3]); not (z[2], b[0]); assign z[3] = one & ~nul; assign v = c ? 4'bz : a; pullup p [3:0] (v);
endmodule
