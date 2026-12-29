module h2 #(parameter int unsigned N=4, parameter bit [N-1:0][3:0] INIT='{4'd1,4'd2,4'd3,4'd4})(input logic clk,rst, input logic [N-1:0] req, input logic [N-1:0][3:0] w, input logic ld, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] idx, output logic any);
 // weighted round robin
 logic [N-1:0][3:0] cr, crn; logic [N-1:0] el; int sel;
 always_comb begin crn=cr; foreach (el[i]) el[i]=req[i]&&cr[i]!=0; if (!(|el)&&|req) begin foreach (crn[i]) crn[i]=w[i]; el=req; end sel=-1; for (int i=N-1;i>=0;i--) if (el[i]) sel=i; gnt='0; any=sel>=0; if (any) begin gnt[sel]=1'b1; if (crn[sel]!=0) crn[sel]--; end idx=any?sel[$clog2(N)-1:0]:'0; end
 always_ff @(posedge clk) if (rst) cr<=INIT; else if (ld) cr<=w; else cr<=crn;
endmodule
