module t(input clk, input rst_n, set, input [7:0] a, output logic [7:0] y,e,y1,e1,y2,e2);
always_ff @(posedge clk or negedge rst_n or posedge set) if (!rst_n) y<=1; else if (set) y<=8'hff; else y<=a;
always @(posedge clk, negedge rst_n) begin if (~rst_n) y1<=0; else begin y1<=y1+a; if (a[0]) y1[3:0]<=0; end end
reg d; always @(posedge clk or negedge rst_n) if (!rst_n) d<=0; else d<=~d; always @(posedge d) y2<=a; always @(negedge d) e2<=a; assign e=y; assign e1=y1;
endmodule
