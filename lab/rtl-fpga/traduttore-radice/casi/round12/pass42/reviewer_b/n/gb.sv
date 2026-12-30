module b1(input logic [7:0] a, output logic [7:0] y, z);
 function automatic int f(input int x, input int k); return (x / k) + 1; endfunction
 localparam bit [7:0] P = f(100, 0);
 assign y = f(a, 3); assign z = P;
endmodule
module b2(input logic [7:0] a, output logic [7:0] y, z);
 function automatic int f(input int x, input int k); return (x / k) == 0 ? 3 : 7; endfunction
 localparam bit [7:0] P = f(100, 0);
 assign y = f(a, 3); assign z = P;
endmodule
module b3(input logic [7:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] f(input logic [31:0] x, input int k); return x[k*8+:8] == 0 ? 3 : 7; endfunction
 localparam bit [7:0] P = f(32'h12345678, 4);
 assign y = f({4{a}}, 3); assign z = P;
endmodule
module b4(input logic [7:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] f(input logic [31:0] x, input int k); logic [7:0] r; r = 8'h11; r[k] = x[0]; return r; endfunction
 localparam bit [7:0] P = f(32'h12345679, 10);
 assign y = f({4{a}}, 3); assign z = P;
endmodule
module b5(input logic [7:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] f(input logic [7:0] x, input int k); logic [7:0] r [4]; for (int i = 0; i < 4; i++) r[i] = x + i; return r[k]; endfunction
 localparam bit [7:0] P = f(8'h20, 5);
 assign y = f(a, 3); assign z = P;
endmodule
module b6(input logic [7:0] a, output logic [7:0] y, z);
 localparam logic [7:0] T [4] = '{1,2,3,4};
 function automatic logic [7:0] f(input int k); return T[k]; endfunction
 localparam bit [7:0] P = f(5);
 assign y = a ^ f(3); assign z = P;
endmodule
module b7(input logic [7:0] a, output logic [7:0] y, z);
 function automatic int f(input int x, input int k); return 2 ** k; endfunction
 localparam int P = f(100, -1);
 assign y = a ^ f(a, 3); assign z = P;
endmodule
module b8(input logic [7:0] a, output logic [7:0] y, z);
 localparam logic [31:0] T = 32'h04030201;
 function automatic logic [7:0] sel(input int k); return T[k*8 +: 8]; endfunction
 if (sel(4) == 8'h01) assign z = 8'hbb; else assign z = 8'haa;
 assign y = a ^ sel(3);
endmodule
