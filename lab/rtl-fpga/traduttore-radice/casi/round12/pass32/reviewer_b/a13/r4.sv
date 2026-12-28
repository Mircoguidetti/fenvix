module g(output logic [7:0] id[2]); assign id[0]=8'h42, id[1]=8'h43; endmodule
module r4(input clk, output logic [7:0] a,b); logic [7:0] m[2]='{0,0}; g u(m); initial begin a=m[0]; b=m[1]; end always_ff @(posedge clk) a<=a+m[1]; endmodule
