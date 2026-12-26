module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [3:0] x; logic signed [3:0] z;} s_t; s_t p,q,s;
assign p=a; assign q=b; assign s = i[0]?p:q; assign y=s.z+sa; assign r = 64'($signed(i[0]?a[3:0]:b[3:0]))+64'(sa);

endmodule
