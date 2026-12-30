// top w1a
// top w1b
// top w1c
// top w1d
// top w1e
// top w1f
// top w1g
`ifndef N
`define N 8
`endif
module w1a #(parameter N=`N)(input logic clk, input logic [7:0] o, input logic [N-1:0] d, output logic [N-1:0] y); always_ff @(posedge clk) for (int i=0;i<N;i++) y[i+o]<=d[i]; endmodule
module w1b #(parameter N=`N)(input logic clk, input logic [7:0] o, input logic [N-1:0][3:0] d, output logic [N-1:0][3:0] y); always_ff @(posedge clk) for (int i=0;i<N;i++) y[i]<=d[i+o]; endmodule
module w1c #(parameter N=`N)(input logic clk, input logic [7:0] o, input logic [N-1:0][3:0] d, output logic [N-1:0][3:0] y); logic [N-1:0][3:0] t; always_comb for (int i=0;i<N;i++) begin if (d[i][0]) t[i]=d[i]; else t[i]=y[N-1-i]; end always_ff @(posedge clk) for (int i=0;i<N;i++) begin y[i]<=t[i]; if (i>0) y[i][1:0]<=y[i-1][3:2]; end endmodule
module w1d #(parameter N=`N)(input logic clk, input logic [7:0] o, input logic [N-1:0][3:0] d, output logic [3:0] y [N]); always_ff @(posedge clk) for (int i=0;i<N;i++) begin y[i]<=d[i]; if (i>0) y[i][1:0]<=y[i-1][3:2]; end endmodule
module w1e #(parameter N=`N)(input logic clk, input logic [7:0] o, input logic [N-1:0][3:0] d, output logic [7:0] s, output logic [N-1:0][7:0] y); logic [7:0] k; always_comb begin s=k; for (int i=0;i<N;i++) begin s=s+d[i]; y[i]=s/d[i]; end end always_ff @(posedge clk) begin k<=s; end endmodule
module w1f #(parameter N=`N)(input logic clk, input logic [7:0] o, input logic [N-1:0][3:0] d, output logic [N-1:0][3:0] y); logic [N-1:0][3:0] q; always @(posedge clk) for (int i=0;i<N;i++) q[i]=d[i]; always @(posedge clk) for (int i=0;i<N;i++) y[i]<=q[i]; endmodule
module w1g #(parameter N=`N)(input logic clk, input logic [7:0] o, input logic [N-1:0][3:0] d, output logic [N-1:0][15:0] y); always_ff @(posedge clk) for (int i=0;i<N;i++) begin logic [15:0] v; if (d[i][0]) v=16'(d[i]); y[i]<=v; end endmodule
