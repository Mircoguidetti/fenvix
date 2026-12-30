module x21(input logic clk, input logic [3:0] a, output logic [15:0] y); genvar i; generate for (i=0;i<16;i=i+1) begin : d assign y[i] = (a == i) ? 1'b1 : 1'b0; end endgenerate
endmodule
