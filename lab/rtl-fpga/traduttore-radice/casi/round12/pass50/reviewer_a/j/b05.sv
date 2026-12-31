module t(input clk, rst, input [7:0] d, input wr, rd, output logic [7:0] q, output logic e, f);
 logic [7:0] sr [4]; logic [2:0] n; assign e=n==0, f=n==4, q=sr[0];
 always_ff @(posedge clk) if (rst) n<=0; else begin automatic logic [2:0] m = n; if (rd&&!e) begin for (int i=0;i<3;i++) sr[i]<=sr[i+1]; m--; end if (wr&&!f) begin sr[m[1:0]]<=d; m++; end n<=m; end
endmodule
