module r1(input logic clk, input logic [7:0] x, output logic [7:0] y); logic [3:0] v; assign v[0]=x[0]; always_ff @(posedge clk) v[3:1]<=v[2:0]; assign y=v; endmodule
module r2(input logic clk, input logic [7:0] x, output logic [7:0] y); logic [3:0] v; assign v[0]=x[0]; always_ff @(posedge clk) v[3:1]<=v[2:0]; assign y=v[3]; endmodule
interface if1(input logic clk); logic [3:0] v; endinterface
module r3(input logic clk, input logic [7:0] x, output logic [7:0] y); if1 b(clk); assign b.v[0]=x[0]; always_ff @(posedge clk) b.v[3:1]<=b.v[2:0]; assign y=b.v[3]; endmodule
module r4(input logic clk, input logic [7:0] x, output logic [7:0] y); if1 b(clk); assign b.v[0]=x[0]; for (genvar i=1;i<4;i++) always_ff @(posedge clk) b.v[i]<=b.v[i-1]; assign y=b.v; endmodule
module r5(input logic clk, input logic [7:0] x, output logic [7:0] y); if1 b(clk); assign b.v[0]=x[0]+x[1]; always_ff @(posedge clk) b.v[3:1]<=b.v[2:0]; assign y=b.v; endmodule
module r6(input logic clk, input logic [7:0] x, output logic [7:0] y); if1 b(clk); if1 c(clk); assign b.v[0]=x[0]; assign c.v=b.v; always_ff @(posedge clk) b.v[3:1]<=b.v[2:0]; assign y=c.v; endmodule
