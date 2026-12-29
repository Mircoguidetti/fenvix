// ascending packed dims, enum-indexed arrays, N=1 instances, masks with shift by width, onehot, tasks with outputs, unique0 if
package op; typedef enum logic [1:0] {QI,QO,QW} qe; typedef struct packed {logic [0:7] a; logic [0:1][3:0] b;} asc_t; endpackage
module arb1 #(parameter N=1)(input clk, rst, input [N-1:0] r, output logic [N-1:0] g); localparam LW=N>1?$clog2(N):1; logic [LW-1:0] p; always_comb begin g='0; for (int i=0;i<N;i++) if (g=='0 && r[(int'(p)+i)%N]) g[(int'(p)+i)%N]=1'b1; end always_ff @(posedge clk) if (rst) p<='0; else if (|g) for (int i=0;i<N;i++) if (g[i]) p<=LW'((i+1)%N); endmodule
module o1 import op::*; (input clk, rst, input [15:0] d, input [4:0] n, input qe s, output asc_t q, output logic [15:0] mk, sw, output logic oh, output logic [2:0] c3, output [4:0] g, output g1);
 logic [15:0] cr [QI:QW]; always_ff @(posedge clk) if (rst) cr<='{default:'0}; else if (s<=QW) cr[s]<=cr[s]+d; else cr[QI]<='1;
 task automatic sp(input logic [15:0] x, output logic [7:0] h, output logic [7:0] l); h={<<{x[15:8]}}; l=x[7:0]; endtask
 always_comb begin automatic asc_t t; t=asc_t'(cr[QO]); q=t; q.a[0:3]=t.a[4:7]; q.b[1]=t.b[0]; mk=16'hffff>>(16-n); sp(cr[QW],sw[15:8],sw[7:0]); oh=$onehot(d); c3=3'($countones(d[6:0])); end
 arb1 #(5) a5(clk,rst,d[4:0],g); arb1 #(1) a1(clk,rst,d[5],g1);
endmodule
