module t(input clk, input [15:0] a, output logic [15:0] o);
 task automatic rot(input int n, inout logic [15:0] v); if (n > 0) begin v = {v[14:0], v[15] ^ v[3]}; rot(n-1, v); end endtask
 always_comb begin o = a; rot(5, o); end
endmodule
