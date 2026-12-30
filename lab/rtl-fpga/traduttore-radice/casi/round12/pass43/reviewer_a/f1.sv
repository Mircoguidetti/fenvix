module f1(input clk, input [31:0] x, output [31:0] y);  // chain: g called in a parameter, lane inside g
 function automatic [7:0] lane(input [31:0] v, input int k); return v[k*8 +: 8]; endfunction
 function automatic [7:0] g(input [31:0] v, input int k); return lane(v, k+1); endfunction
 localparam P = g(32'h12345678, 3) == 8'h78 ? 1 : 0;
 assign y = P ? x : g(x, 1);
endmodule
package pf; function automatic [7:0] lane(input [31:0] v, input int k); return v[k*8 +: 8]; endfunction endpackage
module f2(input clk, input [31:0] x, output [31:0] y);
 import pf::*;
 localparam [7:0] P = pf::lane(32'h12345678, 4);
 assign y = P == 8'h78 ? x : 32'(lane(x, 1));
endmodule
module sf2 #(parameter [7:0] Q=0)(input [31:0] x, output [31:0] y); assign y = Q == 8'h78 ? x : 32'(pf::lane(x, 2)); endmodule
module f3(input clk, input [31:0] x, output [31:0] y);
 sf2 #(.Q(pf::lane(32'h12345678, 4))) u(.x, .y);
endmodule
class kk; endclass
interface ifc; logic [31:0] a; function automatic [7:0] lane(input int k); return a[k*8+:8]; endfunction endinterface
module f4(input clk, input [31:0] x, output [31:0] y);
 function automatic int idx(input int k); return 32 / k; endfunction
 logic [idx(4)-1:0] w; assign w = x[7:0];
 for (genvar i=0;i<4;i++) begin if (idx(i) == 32'd0) assign y[i*8+:8] = w; else assign y[i*8+:8] = ~w + 8'(idx(2)); end
endmodule
module f5(input clk, input [31:0] x, output [31:0] y);  // same call in generate for and with one not good
 function automatic [7:0] lane(input [31:0] v, input int k); return v[k*8 +: 8]; endfunction
 for (genvar i=0;i<5;i++) begin: h localparam [7:0] C = lane(32'h12345678, i); if (i<4) assign y[8*i+:8] = lane(x, i) + C + (h[4].C == 8'h78 ? 1 : 0); end
endmodule
module f6(input clk, input [31:0] x, output [31:0] y);  // case generate, enum value, default of function arg
 function automatic [7:0] lane(input [31:0] v, input int k = 4); return v[k*8 +: 8]; endfunction
 typedef enum logic [7:0] {A = lane(32'h12345678), B = 8'h11} en_t;
 assign y = (x[0] ? 32'(A) : 32'(B)) + lane(x, 2);
endmodule
