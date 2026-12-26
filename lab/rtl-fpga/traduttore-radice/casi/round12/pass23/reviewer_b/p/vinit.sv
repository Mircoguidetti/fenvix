module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_ff @(posedge clk) begin automatic logic [7:0] t=a; if(b[0]) begin automatic logic [7:0] u=t+1; t=u; end y<=t; end always_ff @(posedge clk) r<=b[0]?8'(a+1):a;

endmodule
