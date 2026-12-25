module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
function automatic [7:0] g(input [7:0] x); logic [7:0] t; begin t[3:0] = x[3:0]; g = t; end endfunction assign o = g(a); assign o2 = 0;
endmodule
