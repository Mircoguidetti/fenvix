// double buffer sram, byte enables, registered output, read-first / write-first
module sram #(parameter AW=6,DW=32)(input clk, ce, we, input [DW/8-1:0] be, input [AW-1:0] a, input [DW-1:0] d, output logic [DW-1:0] q);
 logic [DW-1:0] m [0:(1<<AW)-1];
 always_ff @(posedge clk) if (ce) begin if (we) begin for (int i=0;i<DW/8;i++) if (be[i]) m[a][8*i+:8] <= d[8*i+:8]; end else q <= m[a]; end
endmodule
module b03(input clk, rst_n, input wv, input [5:0] wa, input [31:0] wd, input [3:0] wb, input rv, input [5:0] ra, input swap, output logic [31:0] rd, output logic rvq, output logic sel);
 logic [1:0][31:0] q; logic selq; logic [1:0] ce, we; logic [1:0][5:0] a;
 always_comb for (int b=0;b<2;b++) begin we[b]= wv && sel==b[0]; ce[b]= we[b] || (rv && sel!=b[0]); a[b]= sel==b[0]?wa:ra; end
 for (genvar b=0;b<2;b++) begin:B sram u(.clk,.ce(ce[b]),.we(we[b]),.be(wb),.a(a[b]),.d(wd),.q(q[b])); end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin sel<=0; selq<=0; rvq<=0; end else begin if (swap) sel<=~sel; selq<=~sel; rvq<=rv; end
 assign rd = q[selq];
endmodule
