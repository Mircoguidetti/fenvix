//C clk=2,ck2=6@1
module f1c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] x); return ck2 ? x : 8'h0; endfunction
 always_ff @(posedge clk) q <= f(d);
endmodule
