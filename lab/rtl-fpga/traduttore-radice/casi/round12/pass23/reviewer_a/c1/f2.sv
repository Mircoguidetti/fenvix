//# f2
module t(input clk, input [7:0] d, output logic [31:0] o); 
typedef struct packed {logic [7:0] a; logic signed [7:0] b; logic [15:0] c;} s;
function automatic s f(input logic signed [7:0] p); s x; x = '0; x.a = p >>> 2; x.b = p / 3; x.c = p * 5; x.c[3:0] = ~x.b[3:0]; {x.a[0], x.c[15]} = 2'b10; return x; endfunction
localparam s P = f(-8'sd77); assign o = P ^ (d == 8'hb3 ? f(d) : 0); endmodule
