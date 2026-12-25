module t(input signed [3:0] s, input [3:0] u, output logic [7:0] o, p);
 function automatic [7:0] f(input [7:0] a); return a; endfunction
 assign o = f(s); assign p = f(s + u);
endmodule
