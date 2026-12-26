module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_ff @(posedge clk) begin logic [7:0] t; t=a; for(int k=0;k<2;k++) begin automatic int u=0; u+=k+1; t+=u; end y<=t; end always_ff @(posedge clk) r<=8'(a+3);

endmodule
