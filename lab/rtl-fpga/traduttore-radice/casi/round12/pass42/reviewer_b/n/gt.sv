module a1(input logic [31:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 localparam logic [7:0] P = lane(32'h12345678, 4);
 assign y = lane(a, 1); assign z = P + 8'd1;
endmodule
module a2(input logic [31:0] a, input logic [1:0] s, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 function automatic logic [7:0] two(input logic [31:0] x, input int k); return lane(x, k+1) ^ lane(x,k); endfunction
 assign y = two(a, 3); assign z = two(a, s);
endmodule
module a3(input logic [31:0] a, input logic signed [3:0] s, output logic [7:0] y);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 assign y = lane(a, s);
endmodule
module a4(input logic [31:0] a, input logic [2:0] s, output logic [7:0] y);
 function automatic logic [7:0] lane(input logic [31:0] x, input logic [1:0] k); return x[k*8 +: 8]; endfunction
 assign y = lane(a, s);
endmodule
module a5(input logic [31:0] a, output logic [7:0] y [4]);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k = 5); return x[k*8 +: 8]; endfunction
 always_comb for (int i = 0; i < 4; i++) y[i] = i == 3 ? lane(a) : lane(a, i);
endmodule
module a6(input logic [31:0] a, output logic [7:0] y [4]);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 always_comb for (int i = 0; i < 4; i++) y[i] = lane(.k(i+1), .x(a));
endmodule
module a7(input logic [31:0] a, output logic [7:0] y [4]);
 task automatic lane(input logic [31:0] x, input int k, output logic [7:0] r); r = x[k*8 +: 8]; endtask
 always_comb for (int i = 0; i < 4; i++) begin int j; j = i; if (i == 2) j = 4; lane(a, j, y[i]); end
endmodule
module a8(input logic clk, input logic [31:0] a, output logic [7:0] y);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 int q; initial q = 5; always_ff @(posedge clk) y <= lane(a, q);
endmodule
package pk; function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction endpackage
module a9s #(parameter int K = 0)(input logic [31:0] a, output logic [7:0] y); assign y = pk::lane(a, K); endmodule
module a9(input logic [31:0] a, output logic [7:0] y, z); a9s #(1) u(a, y); a9s #(4) v(a, z); endmodule
module a10(input logic [31:0] a, output logic [7:0] y, z);
 function automatic logic [7:0] lane(input logic [31:0] x, input byte k); return x[k*8 +: 8]; endfunction
 assign y = lane(a, 1); assign z = lane(a, 260);
endmodule
module a11(input logic [31:0] a, input logic [2:0] s, output logic [7:0] y);
 function automatic logic [7:0] lane(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 class c; static function logic [7:0] g(input logic [31:0] x, input int k); return x[k*8 +: 8]; endfunction endclass
 assign y = c::g(a, 2) ^ c::g(a, s);
endmodule
