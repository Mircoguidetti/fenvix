module g(output logic id); assign id=1'b1; endmodule
module r7(input clk, input d, output logic q); logic [1:0] en[2]='{0,0}; g u(en[0][1]); initial q=en[0][1]; always_ff @(posedge clk) q<=q^d; endmodule
