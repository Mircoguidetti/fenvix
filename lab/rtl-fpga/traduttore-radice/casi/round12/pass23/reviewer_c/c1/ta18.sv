
module ta18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [15:0] r=0; always_ff @(posedge clk) begin automatic logic [15:0] t=r; if(en) t=t+1; if(t inside {[5:9]}) t=t+a[1:0]; r<=t; end assign y=r; logic [15:0] q=0; wire [15:0] n=q+en; always_ff @(posedge clk) q<=n>=5&&n<=9?n+a[1:0]:n; assign e=q; endmodule 
