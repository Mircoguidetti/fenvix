module g(output logic [7:0] id); assign id=8'h42; endmodule
module r5(input clk, output logic [7:0] a); logic [7:0] m[2]='{0,0}; g u(m[0]); g v(m[1]); initial a=m[0]; always_ff @(posedge clk) a<=a+m[1]; endmodule
