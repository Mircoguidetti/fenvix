module dv2(input clk, input rst_n, input en, input [7:0] a, b, output [7:0] y1, y2, y3, y4, y5);
 logic [7:0] r,s,t,v,w,x,p,q;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) r <= 0; else if (en) r <= a;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else if (en) s <= a;
 always_ff @(posedge clk) begin t <= a ^ b; v <= b ^ a; end
 always_ff @(posedge clk) begin if (en) w <= a; x <= en ? a : x; end
 always_ff @(posedge clk) begin p <= r; q <= s; end
 assign y1 = r / s; assign y2 = t / v; assign y3 = w / x; assign y4 = p / q; assign y5 = (r + 8'd1 - 8'd1) / s;
endmodule
