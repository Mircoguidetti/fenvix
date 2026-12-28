module tie(output logic o); assign o=1'b1; endmodule
module p1(input clk, input [3:0] d, output logic [3:0] q); logic rst_n=0; tie u(.o(rst_n)); initial q=5; always_ff @(posedge clk or negedge rst_n) if(!rst_n) q<=0; else q<=q+d; endmodule
