module g2(input [11:0] a, input [4:0] b, output [15:0] y, z, output [11:0] w, v, output [6:0] u, output [19:0] t);
  assign y = {<<8{a}}, z = {<<4{a}}, w = {<<5{a}}, v = {>>3{a}}, u = {<<{b, 2'b01}}, t = {<<4{a, b[3:0]}};
endmodule
