module r4 #(parameter int M = 3)(input clk, output [7:0] o, output e1);
function automatic logic [7:0] f(input int m); logic [3:0] v; v = 0; for (int i = 0; i < m; i++) v[i] = i[0] ^ 1; f = v; endfunction
function automatic logic [7:0] h(input int k); return f(k * 2); endfunction
localparam logic [7:0] K = h(M); assign o = K; assign e1 = K != 5;
endmodule
