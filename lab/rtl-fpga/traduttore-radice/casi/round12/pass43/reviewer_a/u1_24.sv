interface pif #(parameter W=8); logic v; logic [W-1:0] d; modport s(output v, d); modport m(input v, d); endinterface
module pe(input clk, rst, pif.m li, ui, pif.s ro, bo, input clr, output logic signed [31:0] acc);
 always_ff @(posedge clk or posedge rst) if (rst) begin ro.v<=0; ro.d<=0; bo.v<=0; bo.d<=0; acc<=0; end else begin ro.v<=li.v; ro.d<=li.d; bo.v<=ui.v; bo.d<=ui.d; if (clr) acc<=0; else if (li.v&ui.v) acc <= acc + $signed(li.d)*$signed(ui.d); end endmodule
module u1_24(input clk, rst, clr, input [23:0][7:0] a, w, input [23:0] va, vw, input [4:0] r, c, output logic signed [31:0] y);
 pif h[25*24](); pif v[25*24](); logic signed [31:0] acc [24][24];
 for (genvar i=0;i<24;i++) begin: e assign h[i*25].v = va[i]; assign h[i*25].d = a[i]; assign v[i].v = vw[i]; assign v[i].d = w[i]; end
 for (genvar i=0;i<24;i++) for (genvar j=0;j<24;j++) begin: g pe p(.clk, .rst, .li(h[i*25+j]), .ro(h[i*25+j+1]), .ui(v[i*24+j]), .bo(v[(i+1)*24+j]), .clr, .acc(acc[i][j])); end
 assign y = acc[r][c]; endmodule
