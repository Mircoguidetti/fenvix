interface if1(input logic clk); logic [3:0] v; endinterface
module q1(input logic clk, input logic [7:0] x, output logic [7:0] y); if1 b(clk); assign b.v[0]=x[0]; always_ff @(posedge clk) b.v[3:1]<=b.v[2:0]; assign y=b.v; endmodule
module q2(input logic clk, input logic [7:0] x, output logic [7:0] y); logic [3:0] v; assign v[0]=x[0]; for (genvar i=1;i<4;i++) always_ff @(posedge clk) v[i]<=v[i-1]; assign y=v; endmodule
module q3(input logic clk, input logic [7:0] x, output logic [7:0] y); logic [3:0] v,r; assign v[0]=x[0]; assign v[3:1]=r[3:1]; for (genvar i=1;i<4;i++) always_ff @(posedge clk) r[i]<=v[i-1]; assign y=v; endmodule
interface if4(input logic clk); logic [3:0] v,r; endinterface
module q4(input logic clk, input logic [7:0] x, output logic [7:0] y); if4 b(clk); assign b.v[0]=x[0]; assign b.v[3:1]=b.r[3:1]; for (genvar i=1;i<4;i++) always_ff @(posedge clk) b.r[i]<=b.v[i-1]; assign y=b.v; endmodule
module sq(input logic clk, input logic a, output logic [3:0] v); assign v[0]=a; for (genvar i=1;i<4;i++) always_ff @(posedge clk) v[i]<=v[i-1]; endmodule
module q5(input logic clk, input logic [7:0] x, output logic [7:0] y); sq u(clk,x[0],y[3:0]); assign y[7:4]=0; endmodule
