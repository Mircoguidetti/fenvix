module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_ff @(posedge clk) y<=$past(a[3:0]+b[3:0])+$past(a,1,i[0]); logic [3:0] p; logic [7:0] g; always_ff @(posedge clk) begin p<=a[3:0]+b[3:0]; if(i[0]) g<=a; r<=p+g; end

endmodule
