module b1(input a, r, v, output logic [2:0] y); logic [2:0] s; assign s[0]=a; always_comb begin s[2] = v & s[1]; s[1] = r | ~s[0]; end assign y=s; endmodule
module b2(input a, r, v, output logic [2:0] y); logic [2:0] s; assign s[0]=a; always_comb begin if (r) s[1] = ~s[0]; else s[2]=v; s[2] = v & s[1]; s[1]=a; end assign y=s; endmodule
module b3(input a, r, v, input [1:0] k, output logic [3:0] y); logic [3:0] s; always_comb begin s[k] = a; s[2] = v & s[1]; s[1] = r; s[0]=a; s[3]=v;end assign y=s; endmodule
