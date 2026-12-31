module t(input clk, input [7:0] a, output logic [7:0] y);
 task automatic tk(input int n, ref logic [7:0] z); z[n] = 1; endtask always_comb begin y = a; tk(3, y); end
endmodule
