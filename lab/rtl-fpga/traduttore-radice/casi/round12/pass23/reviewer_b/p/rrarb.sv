module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [2:0] p; logic [7:0] g; always_comb begin g=0; for(int k=0;k<8;k++) begin automatic int z=(p+k)%8; if (a[z]&&g==0) g[z]=1; end end always_ff @(posedge clk) p<= rst?0: (|a ? 3'($clog2(g)+1):p);
logic [15:0] d,m; always_comb begin d={a,a}>>p; m=0; for(int k=7;k>=0;k--) if(d[k]) m=1<<k; end wire [15:0] mm=m<<p; assign y=g; assign r=mm[15:8]|mm[7:0];

endmodule
