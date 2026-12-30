// given_there: the inputs of a function
module f1(input [31:0] x, output [7:0] y, output [7:0] z);
 function automatic [7:0] lane(input [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 localparam [7:0] P = lane(32'h12345678, 4); assign y = lane(x, 3); assign z = P; endmodule
module f2(input [31:0] x, output [7:0] y, output [7:0] z);
 function automatic [7:0] lane(input [31:0] x, input int k); return x[k*8 +: 8]; endfunction
 assign y = lane(x, 4); assign z = lane(x, 0); endmodule
module f3(input [31:0] x, input [2:0] s, output [7:0] y, output [7:0] z);
 function automatic [7:0] lane(input [31:0] x, input logic [1:0] k); return x[k*8 +: 8]; endfunction
 assign y = lane(x, s); assign z = lane(x, 3'd7); endmodule
module f4(input [32:1] x, output logic [7:0] y, output [7:0] z);
 function automatic [7:0] lane(input [32:1] x, input int k); return x[k*8 +: 8]; endfunction
 always_comb begin y = 0; for (int i = 0; i < 4; i++) y ^= lane(x, i); end assign z = lane(x, 1); endmodule
module f5(input [31:0] x, output logic [7:0] y);
 function automatic [7:0] lane(input [31:0] x, input int k); lane = x[k*8 +: 8]; endfunction
 function automatic [7:0] two(input [31:0] x, input int k); two = lane(x, k + 1); endfunction
 always_comb begin y = 0; for (int i = 0; i < 4; i++) y ^= two(x, i); end endmodule
module f6(input [31:0] x, output logic [7:0] y);
 function automatic [7:0] lane(input [31:0] x, input int k = 4); lane = x[k*8 +: 8]; endfunction
 assign y = lane(x) ^ lane(x, 1); endmodule
module f7(input [31:0] x, output logic [7:0] y);
 task automatic up(inout int k); k = k + 1; endtask
 function automatic [7:0] lane(input [31:0] x, input int k); up(k); lane = x[k*8 +: 8]; endfunction
 assign y = lane(x, 3); endmodule
module f8(input clk, input [31:0] x, output logic [7:0] y); wire [2:0] n = 4;
 function automatic [7:0] lane(input [31:0] x, input int k); lane = x[k*8 +: 8]; endfunction
 always_ff @(posedge clk) y <= lane(x, n); endmodule
module f9(input clk, input [31:0] x, output logic [7:0] y);
 function automatic [7:0] lane(input [31:0] x, input int k); lane = x[k*8 +: 8]; endfunction
 function automatic [7:0] rec(input [31:0] x, input int k); rec = k == 0 ? 8'h0 : lane(x, k) ^ rec(x, k - 1); endfunction
 localparam [7:0] Q = rec(32'h01020304, 4);
 always_ff @(posedge clk) y <= lane(x, 2) ^ Q; endmodule
