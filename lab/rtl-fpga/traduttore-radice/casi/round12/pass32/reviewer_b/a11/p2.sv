module tie(output logic o); assign o=1'b0; endmodule
module p2(input clk, input [3:0] d, output logic [3:0] q); logic rst=1; tie u(.o(rst)); initial q=5; always_ff @(posedge clk or posedge rst) if(rst) q<=0; else q<=q+d; endmodule
