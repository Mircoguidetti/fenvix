module a1(input [31:0] x, output [7:0] y, output [31:0] z);
 function automatic [7:0] lane(input [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 assign y = lane(x, 3);
 if (lane(32'h12345678, 4) == 8'h78) assign z = x; else assign z = ~x;
endmodule
module a2(input [31:0] x, output [7:0] y, output [31:0] z);
 function automatic [7:0] lane(input [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 assign y = lane(x, 3);
 localparam int N = lane(32'h12345678, 4) == 8'h78 ? 3 : 1; assign z = x + N;
endmodule
module a3(input [31:0] x, output [7:0] y, output [31:0] z);
 function automatic logic [7:0] tab(input int k); logic [7:0] t [4]; t = '{8'd1, 8'd2, 8'd3, 8'd4}; return t[k]; endfunction
 assign y = tab(3) ^ x[7:0];
 if (tab(4) == 1) assign z = x; else assign z = ~x;
endmodule
module a4(input [31:0] x, output [7:0] y, output [31:0] z);
 localparam logic [31:0] T = 32'h12345678; function automatic [7:0] lane(input int k); return T[k*8 +: 8]; endfunction
 always_comb begin z = 0; for (int i = 0; i < 4; i++) z ^= {4{lane(i)}} & x; end
 if (lane(4) != 0) assign y = x[7:0]; else assign y = ~x[7:0];
endmodule
