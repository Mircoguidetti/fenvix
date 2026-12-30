interface ifc(input logic [31:0] a); 
 function automatic logic [7:0] lane(input int k); return a[k*8 +: 8]; endfunction
 logic [7:0] q; assign q = lane(1);
 modport m(import lane, input a);
endinterface
module c1s(ifc.m i, output logic [7:0] y); assign y = i.lane(4) + 8'd1; endmodule
module c1(input logic [31:0] a, output logic [7:0] y, z); ifc u(a); assign z = u.q; c1s v(u, y); endmodule
module c2s(input logic [31:0] a, output logic [7:0] y); function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction assign y = lane(a, 1); endmodule
module c2(input logic [31:0] a, output logic [7:0] y, z); c2s u(a, z); assign y = u.lane(a, 4) + 8'd1; endmodule
module c3(input logic [31:0] a, output logic [7:0] y, z); 
 class c #(int K = 1); static function logic [7:0] lane(input logic [31:0] x, input int k); return x[k*K +: 8]; endfunction endclass
 assign z = c#(1)::lane(a, 3); assign y = c#(8)::lane(a, 4) + 8'd1; endmodule
module c4s #(int K = 1)(input logic [31:0] a, output logic [7:0] y); function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction assign y = lane(a, K) + 8'd1; endmodule
module c4(input logic [31:0] a, output logic [7:0] y, z); c4s #(1) u(a, z); c4s #(4) v(a, y); endmodule
module c5(input logic [31:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); if (k < 0) return 0; return x[k*8 +: 8] + 8'd1; endfunction
 int n; initial n = 4; assign z = lane(a, 1); assign y = lane(a, n); endmodule
module c6(input logic [31:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8] + 8'd1; endfunction
 assign z = lane(a, 1); assign y = lane(a, signed'(3'd4)); endmodule
module c7(input logic [31:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input real k); return x[int'(k)*8 +: 8] + 8'd1; endfunction
 assign z = lane(a, 1); assign y = lane(a, 3.6); endmodule
