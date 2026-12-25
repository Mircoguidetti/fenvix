module b2 #(parameter W=64)(input clk, start, input [W-1:0] a, b, output logic [W-1:0] q, r, output logic [W-1:0] cq, cr);
 // combinational restoring divider
 always_comb begin automatic logic [W:0] rem; rem='0; cq='0; for (int i=W-1;i>=0;i--) begin rem={rem[W-1:0],a[i]}; if (rem>={1'b0,b}) begin rem=rem-{1'b0,b}; cq[i]=1'b1; end end cr=rem[W-1:0]; end
 always_ff @(posedge clk) if (start) begin q<=cq; r<=cr; end
endmodule
