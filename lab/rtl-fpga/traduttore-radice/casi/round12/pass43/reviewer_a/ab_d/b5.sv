interface mi; logic we; logic [3:0] be; logic [2:0] a; logic [31:0] d; endinterface
module b5s(input clk, mi p [2], output [31:0] q); logic [31:0] m [8]; for (genvar i=0;i<2;i++) always_ff @(posedge clk) if (p[i].we) for (int b=0;b<4;b++) if (p[i].be[b]) m[p[i].a][b*8+:8] <= p[i].d[b*8+:8]; assign q=m[p[0].a]; endmodule
module b5(input clk, input [1:0] we, input [1:0][3:0] be, input [1:0][2:0] a, input [1:0][31:0] d, output logic [31:0] q); mi p [2] (); for (genvar i=0;i<2;i++) begin assign p[i].we=we[i]; assign p[i].be=be[i]; assign p[i].a=a[i]; assign p[i].d=d[i]; end b5s u(.*); endmodule
