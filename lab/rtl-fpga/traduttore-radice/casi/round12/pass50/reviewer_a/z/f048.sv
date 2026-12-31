module t(input clk, input [7:0] a, output logic [7:0] y);
 function automatic logic [7:0] rv(logic [7:0] x, int n); return n == 0 ? 8'h0 : {rv(x >> 1, n-1)} << 1 | x[0]; endfunction assign y = rv(a, 4);
endmodule
