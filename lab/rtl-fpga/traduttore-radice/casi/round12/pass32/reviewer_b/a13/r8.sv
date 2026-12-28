module g(output logic [7:0] id); assign id=8'h42; endmodule
module r8(input clk, input [1:0] i, output logic [7:0] a, y); logic [7:0] m[4]='{1,2,3,4}; g u(m[2]); initial begin a=0; for(int k=0;k<4;k++) a^=m[k]; end always_ff @(posedge clk) begin a<=a+m[i]; y<=m[2]; end endmodule
