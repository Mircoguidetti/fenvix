module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[8]; logic [3:0] wp,rp; logic [7:0] n[8]; logic [3:0] c; logic [2:0] h,t2; wire full=(wp[2:0]==rp[2:0])&&wp[3]!=rp[3]; wire emp=wp==rp;
always_ff @(posedge clk) if (rst) begin wp<=0;rp<=0; end else begin if(b[0]&&!full) begin m[wp[2:0]]<=a; wp<=wp+1'b1; end if(b[1]&&!emp) rp<=rp+1'b1; end
always_ff @(posedge clk) if (rst) begin c<=0;h<=0;t2<=0; end else begin if(b[0]&&c<8) begin n[h]<=a;h<=h+1; end if(b[1]&&c>0) t2<=t2+1; c<=c+(b[0]&&c<8)-(b[1]&&c>0); end
assign y={full,emp,emp?8'd0:m[rp[2:0]],4'(wp-rp)}; assign r={c==8,c==0,c==0?8'd0:n[t2],c};

endmodule
