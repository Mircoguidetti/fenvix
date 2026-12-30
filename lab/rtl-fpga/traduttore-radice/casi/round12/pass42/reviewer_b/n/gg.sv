module e1 #(int K = 12)(input logic [95:0] a, output logic [7:0] y); always_comb if (a[K*8 +: 8] == 0) y = 3; else y = 7; endmodule
module e2(input logic [95:0] a, output logic [7:0] y); function automatic logic [7:0] lane(input logic [95:0] x, input int k); logic [7:0] r; if (x[k*8 +: 8] == 0) r = 3; else r = 7; return r; endfunction 
 assign y = lane(a, 12); endmodule
module e3(input logic [95:0] a, output logic y); function automatic bit lane(input logic [95:0] x, input int k); return x[k*8 +: 8] == 0; endfunction 
 assign y = lane(a, 12); endmodule
module e4 #(int K = 12)(input logic [95:0] a, output logic y); bit q; assign q = a[K*8 +: 8] == 0; assign y = q; endmodule
