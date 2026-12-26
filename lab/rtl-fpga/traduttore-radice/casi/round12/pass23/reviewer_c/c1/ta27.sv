
module ta27(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] s=a; assign y=s inside {[8'h10:8'h1f],8'h80} ? {4'd0,s[3:0]} : -8'd1; assign e=(a[7:0]>=16&&a[7:0]<=31)||a[7:0]==128?a[3:0]:64'hffffffffffffffff; endmodule 
