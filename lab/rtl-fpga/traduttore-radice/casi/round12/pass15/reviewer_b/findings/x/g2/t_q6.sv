module pw #(parameter P=0)(input clk, input [7:0] d, input [2:0] r, output [7:0] y); logic [7:0] m [8];
 always_ff @(posedge clk) m[P] <= d;
 assign y = m[r]; endmodule
module gw(input clk, input [7:0] d, input [2:0] r, output [7:0] y); logic [7:0] m [8]; 
 for (genvar i=0;i<2;i++) always_ff @(posedge clk) if (d[i]) m[i*8] <= d + i;
 assign y = m[r]; endmodule
module sr #(parameter W=8)(input clk, input d, output logic [W-1:0] q);
 always_ff @(posedge clk) for (int i=0;i<W;i++) q[i] <= i==0 ? d : q[i-1];
 endmodule
module we #(parameter W=8)(input clk, input [2:0] p, input d, output logic [W-1:0] q);
 always_ff @(posedge clk) q[p] <= d;
 endmodule
module t_q6(input clk, input [2:0] p, input d, output [7:0] y, output [3:0] z); we #(8) u(clk, p, d, y); we #(4) v(clk, p, d, z); endmodule
