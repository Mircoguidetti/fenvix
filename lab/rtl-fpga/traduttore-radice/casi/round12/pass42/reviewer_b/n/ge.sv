module e1(input logic [95:0] a, output logic [7:0] y); function automatic logic [7:0] lane(input logic [95:0] x, input int k); return x[k*8 +: 8] == 0 ? 3 : 7; endfunction 
 assign y = lane(a, 12); endmodule
module e2(input logic [7:0] a, output logic [7:0] y); localparam logic [31:0] T = 32'h12345678; function automatic logic [7:0] lane(input int k); return T[k*8 +: 8] + 8'd1; endfunction 
 assign y = a ^ lane(4); endmodule
module e3(input logic [7:0] a, output logic [7:0] y); localparam logic [28:0] T = 29'h12345678; function automatic logic [7:0] lane(input int k); return T[k*8 +: 8] + 8'd1; endfunction 
 assign y = a ^ lane(3); endmodule
module e4(input logic [7:0] a, output logic [7:0] y); localparam logic [95:0] T = 96'h112233445566778899aabbcc; function automatic logic [7:0] lane(input logic [7:0] x, input int k); return x + T[k*8+4 +: 8] ; endfunction 
 assign y = lane(a, 11); endmodule
module e5(input logic [7:0] a, output logic [7:0] y); localparam logic [31:0] T = 32'h12345678; function automatic logic [7:0] lane(input logic [7:0] x, input int k); return x + T[k*8 +: 8]; endfunction 
 assign y = lane(a, 4); endmodule
module e6(input logic [7:0] a, output logic [7:0] y); localparam logic [31:0] T = 32'h12345678; function automatic logic [7:0] lane(input logic [7:0] x, input int k); return x + T[k*8+4 +: 8]; endfunction 
 assign y = lane(a, 3); endmodule
module e7(input logic [7:0] a, output logic [7:0] y); function automatic logic [7:0] f(input logic [7:0] x, input int k); return x ^ (8'(100 / k) + 8'd1); endfunction 
 assign y = f(a, 0); endmodule
module e8(input logic [7:0] a, output logic [7:0] y); wire signed [7:0] m = -1;  function automatic logic signed [7:0] f(input logic signed [7:0] x, k); return x / k; endfunction 
 assign y = f(a, m); endmodule
module e9(input logic [7:0] a, output logic [7:0] y); function automatic logic signed [7:0] f(input logic signed [7:0] x, k); return x / k; endfunction 
 assign y = f(-128, a) ; endmodule
module e10(input logic [7:0] a, output logic [7:0] y); wire signed [7:0] m = -1;  function automatic logic signed [7:0] f(input logic signed [7:0] x, k); return x / k; endfunction 
 assign y = f(-128, m) ^ a; endmodule
