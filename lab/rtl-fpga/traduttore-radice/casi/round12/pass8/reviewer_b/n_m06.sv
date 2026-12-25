module t(input clk, input [7:0] d, input [1:0] n, input rst, output logic [2:0] q, output logic [69:0] w, output logic [7:0] h, output logic [2:0] sc, sq);
 always_ff @(posedge clk) if (rst) q<=d[2:0]; else for (int i=0;i<3;++i) q[i] <= (i>0)?q[i-1]:d[0];
 always_ff @(posedge clk) for (int i=0;i<70;++i) w[i] <= (i>0)?w[i-1]:d[1];
 always_ff @(posedge clk) for (int i=0;i<int'(n);++i) h<=h+8'd1;
 always_ff @(posedge clk) for (int i=0;i<3;++i) begin sc[i]<=sq[0]; sq[0]<=d[3]; sq[2:1]<=d[5:4]; end
endmodule
