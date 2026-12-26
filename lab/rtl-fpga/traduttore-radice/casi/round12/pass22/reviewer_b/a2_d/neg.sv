module t(input clk, input [7:0] a, input [2:0] i, output [3:0] y,e, output logic [7:0] y1,e1, y2, e2, output [3:0] y3,e3);
assign y = a[i-:4]; wire [10:0] z={a,3'b0}; wire [10:0] zz = z>>i; assign e = zz[3:0];
always_comb begin y1=0; y1[i-:4]=a[3:0]; end
wire [10:0] w = {7'd0,a[3:0]}<<i; assign e1 = w[10:3];
always_ff @(posedge clk) begin y2[i-:4]<=a[3:0]; end
wire [10:0] mm = 11'hf<<i;
always_ff @(posedge clk) begin e2 <= (e2 & ~mm[10:3]) | w[10:3]; end
wire signed [3:0] j = {1'b0,i} - 4'd3; assign y3 = a[j+:4]; assign e3=e;
endmodule
