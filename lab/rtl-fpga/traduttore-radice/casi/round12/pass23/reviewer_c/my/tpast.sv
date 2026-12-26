module xx(input signed [15:0] i, output [63:0] o); assign o=i; endmodule
module tpast(input clk, en, input [15:0] a, b, output logic [63:0] y28, output logic [63:0] e28);
logic signed [7:0] s; assign s=a[7:0]; logic [7:0] u; assign u=b[7:0]; logic signed [3:0] t; assign t=b[3:0]; logic [3:0][3:0] p; assign p=a; logic signed [3:0][3:0] ps; assign ps=a; logic signed [3:0] m[4]; assign m='{a[15:12],a[11:8],a[7:4],a[3:0]};
typedef enum logic signed [2:0] {A0=1,B0=3,C0=-2} en_t; en_t n; assign n=a[1:0]==0?A0:a[1:0]==1?B0:C0; typedef struct packed {logic signed [3:0] x; logic [2:0] y; logic signed z;} st; st r; assign r=a[7:0]; st [1:0] rr; assign rr=a; typedef logic signed [5:0] s6;
function automatic logic signed [6:0] fs(input logic signed [7:0] q); return q>>>1; endfunction function automatic s6 f6(input s6 q); return ~q; endfunction function automatic byte fb(input byte q); return q; endfunction
logic signed [7:0] ref_; always_ff @(posedge clk) ref_<=s;
always_ff @(posedge clk) y28<=$past(s)+s; 
always_ff @(posedge clk) e28<=ref_+s; 
endmodule
