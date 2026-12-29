module c1 #(parameter W=4) (input [2:0] i, input signed [3:0] s, input [7:0] v [-3:4], input [7:-8] w, output [7:0] y, z, a, b, c, d);
 typedef logic [3:0] nib_t; typedef logic signed [3:0] sn_t;
 assign y = v[int'(i)-3]; assign z = v[byte'(i)-3]; assign a = w[W'(i)+i]; assign b = w[nib_t'(i)-3]; assign c = w[sn_t'(i)]; assign d = w[signed'({1'b0,i})-3] ^ w[(s+2)>>>1] ^ w[-s];
endmodule
