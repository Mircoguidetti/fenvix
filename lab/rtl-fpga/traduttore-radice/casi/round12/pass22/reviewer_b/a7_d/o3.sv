module t(input clk, input [7:0] a, input c, output reg [7:0] y,y1,y2,y3);
typedef struct packed {logic [3:0] h; logic [3:0] l;} s;
task k1(input [7:0] x, output s r); begin r.h=x[3:0]; if (x[0]) r.l=x[7:4]; end endtask always @(posedge clk) k1(a,y);
logic [3:0] m[2];
task k2(input [7:0] x, output logic [3:0] r[2]); begin r[x[0]]=x[4:1]; end endtask always @(posedge clk) begin k2(a,m); end assign y1={m[0],m[1]};
task k3(input [7:0] x, output [7:0] r); begin : b if (x[0]) disable b; r=x; end endtask always @(posedge clk) k3(a,y2);
task k4(input [7:0] x, output [7:0] r); begin if (x[0]) return; r=x; end endtask always @(posedge clk) k4(a,y3);
endmodule
