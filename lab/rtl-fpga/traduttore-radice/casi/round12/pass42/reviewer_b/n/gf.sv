module e1(input logic [95:0] a, output logic [7:0] y); function automatic logic [7:0] lane(input logic [95:0] x, input int k); return x[k*8 +: 8] == 0 ? 3 : 7; endfunction 
 assign y = lane(a, 12); endmodule
module e1b #(int K = 12)(input logic [95:0] a, output logic [7:0] y); assign y = a[K*8 +: 8] == 0 ? 3 : 7; endmodule
module e1c(input logic [95:0] a, output logic [7:0] y [2]); function automatic logic [7:0] lane(input logic [95:0] x, input int k); if (x[k*8 +: 8] == 0) return 3; return 7; endfunction 
 assign y[0] = lane(a, 12); assign y[1] = lane(a, 2); endmodule
