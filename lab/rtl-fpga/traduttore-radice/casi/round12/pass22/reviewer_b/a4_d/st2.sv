module t(input clk, input [31:0] a, input [1:0] i, output logic [31:0] y,e,y1,e1,y2,e2);
typedef struct packed {logic [3:0][3:0] h; logic [1:0] m; } s_t; s_t s,r,q; 
assign s='{default:1}; assign y=s; assign e={16'd1,2'd1}; 
assign r='{h:'{default:4'd2}, m:a[1:0]}; assign y1=r; assign e1={16'h2222,a[1:0]};
assign q='{h:'{3:a[3:0],default:'1}, default:'0}; assign y2=q; assign e2={a[3:0],12'hfff,2'd0};
endmodule
