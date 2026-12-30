module rob(input clk, rst_n, input [3:0] av, input [3:0][15:0] ad, input [3:0] cv, input [3:0][$clog2(8)-1:0] ci, output logic [3:0] rv, output logic [3:0][15:0] rd, output logic full);
localparam A=$clog2(8); typedef struct packed {logic v, done; logic [15:0] d;} e_t; e_t e [8]; logic [A-1:0] h, t; logic [A:0] c;
always_ff @(posedge clk or negedge rst_n) begin automatic logic [A-1:0] hh, tt; automatic logic [A:0] cc; if (!rst_n) begin h<=0; t<=0; c<=0; rv<=0; for (int i=0;i<8;i++) e[i]<='0; end else begin hh=h; tt=t; cc=c; rv<=0;
 for (int i=0;i<4;i++) if (cv[i]) e[ci[i]].done <= 1;
 for (int i=0;i<4;i++) begin if (!(e[hh].v && e[hh].done)) break; rv[i]<=1; rd[i]<=e[hh].d; e[hh].v<=0; hh++; cc--; end
 for (int i=0;i<4;i++) if (av[i] && cc < 8) begin e[tt] <= '{v:1, done:0, d:ad[i]}; tt++; cc++; end
 h<=hh; t<=tt; c<=cc; end end
assign full = c > 8-4;
endmodule
