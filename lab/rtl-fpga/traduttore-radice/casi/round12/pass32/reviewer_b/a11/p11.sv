module cfg(output logic [7:0] w, output logic sel); assign w=8'd200, sel=1; endmodule
module p11(input clk, output logic [7:0] c, output logic t); logic [7:0] w='0; logic sel='0; cfg u(.*); initial begin c = sel ? w : 8'd1; t=0; end always_ff @(posedge clk) if(c==0) begin c<=w; t<=~t; end else c<=c-1; endmodule
