//# a6
module c #(parameter logic [7:0] T [0:3] = '{1,2,3,4}, parameter int S [3:0] = '{5,6,7,8})(output logic [31:0] o); genvar i; for (i=0;i<4;i++) assign o[i*8 +: 8] = T[i] ^ S[i]; endmodule
module t(input clk, input [15:0] a, output [95:0] o, output [15:0] p); localparam logic [7:0] K [0:7] = '{8'h10,8'h20,8'h30,8'h40,8'h50,8'h60,8'h70,8'h80}; c u(o[31:0]); c #(.T(K[2:5])) v(o[63:32]); c #('{9,8,7,6}, '{0:1, 3:9, default:2}) w(o[95:64]); assign p = a; endmodule
