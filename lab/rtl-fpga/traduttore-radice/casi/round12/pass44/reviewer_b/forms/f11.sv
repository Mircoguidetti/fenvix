module leaf #(parameter W=1)(input [W-1:0] a, output y); if (W==1) assign y=a[0]; else begin : r wire l,h; leaf #(W/2) u(a[W/2-1:0],l); leaf #(W-W/2) v(a[W-1:W/2],h); assign y=l^h; end endmodule
module f11(input clk, input [12:0] a, output logic y); wire w; leaf #(13) u(a,w); always_ff @(posedge clk) y<=w; endmodule
