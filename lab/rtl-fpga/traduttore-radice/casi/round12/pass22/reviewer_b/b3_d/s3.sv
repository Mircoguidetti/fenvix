module t(input clk, input [7:0] a, output logic [7:0] y,y1);
always_ff @(posedge clk) begin : b logic [7:0] n; if (a[0]) n=a; y<=n; end
always_ff @(posedge clk) begin automatic logic [7:0] n=a; for (int i=0;i<3;i++) begin automatic logic [7:0] m=n; n=m+i; end y1<=n; end
endmodule
