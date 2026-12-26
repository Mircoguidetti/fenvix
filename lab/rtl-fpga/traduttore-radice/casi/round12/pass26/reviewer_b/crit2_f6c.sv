//C clk=2,ck2=6@1
module f6c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 function automatic logic f(input x); return ck2 & x; endfunction
 always_ff @(posedge clk iff f(d[0])) q <= d;
endmodule
