package P; function automatic [7:0] h(input [2:0] a); h = 0; repeat (a * a) h = h + 1; endfunction endpackage module t(input clk, input [2:0] a, output [7:0] y); assign y = P::h(a); endmodule
